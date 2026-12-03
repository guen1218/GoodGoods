package kr.ac.kopo.order.service;

import java.sql.Connection;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import kr.ac.kopo.cart.dao.CartDAO;
import kr.ac.kopo.cart.dao.CartDAOImpl;
import kr.ac.kopo.cart.vo.CartVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.order.dao.OrderDAO;
import kr.ac.kopo.order.dao.OrderDAOImpl;
import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.order.vo.OrderStatVO;
import kr.ac.kopo.order.vo.OrderVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class OrderServiceImpl implements OrderService {

	private final OrderDAO orderDao;
	private final CartDAO cartDao;

	public OrderServiceImpl() {
		this.orderDao = new OrderDAOImpl();
		this.cartDao = new CartDAOImpl();
	}

	@Override
	public int placeDirectOrder(int buyerId, int goodsId, int quantity, OrderVO shippingInfo) throws Exception {
		if (quantity < 1) {
			throw new IllegalArgumentException("주문 수량은 1개 이상이어야 합니다.");
		}
		Map<Integer, Integer> goodsQtyMap = new TreeMap<>();
		goodsQtyMap.put(goodsId, quantity);
		return executeOrderTransaction(buyerId, goodsQtyMap, Collections.emptyList(), shippingInfo);
	}

	@Override
	public int placeCartOrder(int buyerId, List<Integer> cartIds, OrderVO shippingInfo) throws Exception {
		if (cartIds == null || cartIds.isEmpty()) {
			throw new IllegalArgumentException("주문할 장바구니 항목을 선택해주세요.");
		}

		List<CartVO> cartItems = cartDao.findCartListByIdsAndUser(buyerId, cartIds);
		if (cartItems.isEmpty() || cartItems.size() != cartIds.size()) {
			throw new IllegalArgumentException("유효하지 않은 장바구니 항목이 포함되어 있습니다.");
		}

		Map<Integer, Integer> goodsQtyMap = new TreeMap<>();
		for (CartVO c : cartItems) {
			goodsQtyMap.merge(c.getGoodsId(), c.getQuantity(), Integer::sum);
		}

		return executeOrderTransaction(buyerId, goodsQtyMap, cartIds, shippingInfo);
	}

	private int executeOrderTransaction(int buyerId, Map<Integer, Integer> goodsQtyMap,
			List<Integer> cartIdsToClear, OrderVO shippingInfo) throws Exception {

		validateShippingInfo(shippingInfo);

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			List<OrderItemVO> preparedItems = new ArrayList<>();
			int totalAmount = 0;

			// 데드락 방지를 위해 goodsId 오름차순(TreeMap)으로 행 잠금(FOR UPDATE) 및 재고·권한 검증
			for (Map.Entry<Integer, Integer> entry : goodsQtyMap.entrySet()) {
				int goodsId = entry.getKey();
				int reqQty = entry.getValue();

				GoodsVO lockedGoods = orderDao.lockGoodsForOrder(conn, goodsId);
				if (lockedGoods == null || !"ON_SALE".equals(lockedGoods.getStatus())) {
					throw new IllegalStateException("현재 판매 중이 아닌 상품이 포함되어 있어 주문을 진행할 수 없습니다.");
				}
				if (lockedGoods.getSellerId() == buyerId) {
					throw new IllegalArgumentException("본인이 등록한 굿즈([" + lockedGoods.getGoodsName() + "])는 구매할 수 없습니다.");
				}
				if (reqQty > lockedGoods.getStock()) {
					// 재고 부족 시 전체 롤백 후 안내 메시지 출력 (ORDER-001)
					throw new IllegalStateException(
							"[" + lockedGoods.getGoodsName() + "] 상품의 재고가 부족합니다. (요청: "
							+ reqQty + "개 / 현재 잔여 재고: " + lockedGoods.getStock() + "개)");
				}

				OrderItemVO item = new OrderItemVO();
				item.setGoodsId(goodsId);
				item.setSellerId(lockedGoods.getSellerId());
				item.setQuantity(reqQty);
				item.setUnitPrice(lockedGoods.getPrice());
				preparedItems.add(item);

				totalAmount += lockedGoods.getPrice() * reqQty;
			}

			// 1. ORDERS 생성
			int newOrderId = orderDao.nextOrderId(conn);
			shippingInfo.setOrderId(newOrderId);
			shippingInfo.setBuyerId(buyerId);
			shippingInfo.setTotalAmount(totalAmount);
			orderDao.insertOrder(conn, shippingInfo);

			// 2. ORDER_ITEMS 생성 및 3. GOODS 재고 차감
			for (OrderItemVO item : preparedItems) {
				item.setOrderId(newOrderId);
				orderDao.insertOrderItem(conn, item);
				orderDao.decreaseGoodsStock(conn, item.getGoodsId(), item.getQuantity());
			}

			// 4. 장바구니 주문인 경우 선택된 CART 항목 삭제
			if (cartIdsToClear != null && !cartIdsToClear.isEmpty()) {
				cartDao.deleteCartItemsTx(conn, buyerId, cartIdsToClear);
			}

			conn.commit();
			return newOrderId;

		} catch (Exception e) {
			if (conn != null) {
				try {
					conn.rollback();
				} catch (Exception ex) {
					ex.printStackTrace();
				}
			}
			throw e;
		} finally {
			JDBCClose.close(conn);
		}
	}

	@Override
	public List<OrderVO> getBuyerOrderList(int buyerId) {
		List<OrderVO> orders = orderDao.findOrdersByBuyer(buyerId);
		if (orders.isEmpty()) {
			return orders;
		}

		List<Integer> orderIds = new ArrayList<>();
		Map<Integer, OrderVO> orderMap = new HashMap<>();
		for (OrderVO o : orders) {
			orderIds.add(o.getOrderId());
			orderMap.put(o.getOrderId(), o);
		}

		List<OrderItemVO> allItems = orderDao.findOrderItemsByOrderIds(orderIds);
		for (OrderItemVO item : allItems) {
			OrderVO parent = orderMap.get(item.getOrderId());
			if (parent != null) {
				parent.getItems().add(item);
			}
		}
		return orders;
	}

	@Override
	public List<OrderItemVO> getSellerOrderItems(int sellerId) {
		return orderDao.findSalesItemsBySeller(sellerId);
	}

	@Override
	public void updateDeliveryStatus(int sellerId, int orderItemId, String nextStatus) throws Exception {
		int nextStep = statusStep(nextStatus);
		if (nextStep < 1) {
			throw new IllegalArgumentException("올바르지 않은 배송 상태 코드입니다.");
		}

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			OrderItemVO lockedItem = orderDao.lockOrderItemWithBuyer(conn, orderItemId);
			if (lockedItem == null) {
				throw new IllegalArgumentException("존재하지 않는 주문 항목입니다.");
			}
			// 서버 측 seller_id 일치 이중 검증 (SEC-001)
			if (lockedItem.getSellerId() != sellerId) {
				throw new SecurityException("본인이 등록한 굿즈의 주문 항목만 배송 상태를 변경할 수 있습니다.");
			}
			if ("CANCELLED".equals(lockedItem.getItemStatus())) {
				throw new IllegalStateException("취소된 주문 항목의 배송 상태는 변경할 수 없습니다.");
			}

			int currentStep = statusStep(lockedItem.getItemStatus());
			if (nextStep < currentStep) {
				throw new IllegalStateException("이미 진행된 배송 단계(" + lockedItem.getStatusLabel() + ")를 이전 단계로 되돌릴 수 없습니다.");
			}

			orderDao.updateOrderItemStatusTx(conn, orderItemId, nextStatus);
			conn.commit();

		} catch (Exception e) {
			if (conn != null) {
				try {
					conn.rollback();
				} catch (Exception ex) {
					ex.printStackTrace();
				}
			}
			throw e;
		} finally {
			JDBCClose.close(conn);
		}
	}

	@Override
	public void cancelOrderItem(int actorUserId, int orderItemId) throws Exception {
		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			OrderItemVO lockedItem = orderDao.lockOrderItemWithBuyer(conn, orderItemId);
			if (lockedItem == null) {
				throw new IllegalArgumentException("존재하지 않는 주문 항목입니다.");
			}

			// 구매자 본인 또는 해당 굿즈 판매자만 취소 가능 (ORDER-003)
			boolean isBuyer = (lockedItem.getBuyerId() == actorUserId);
			boolean isSeller = (lockedItem.getSellerId() == actorUserId);
			if (!isBuyer && !isSeller) {
				throw new SecurityException("해당 주문의 구매자 또는 판매자만 주문을 취소할 수 있습니다.");
			}

			// 결제완료(PAID) 또는 배송준비(PREPARING) 단계에서만 취소 가능 (ORDER-003)
			if (!lockedItem.isCancellable()) {
				throw new IllegalStateException("결제완료 또는 배송준비 단계에서만 주문을 취소할 수 있습니다. (현재 상태: " + lockedItem.getStatusLabel() + ")");
			}

			// 1. 주문 항목 CANCELLED 변경
			orderDao.updateOrderItemStatusTx(conn, orderItemId, "CANCELLED");

			// 2. 차감되었던 굿즈 재고 즉시 복구
			orderDao.restoreGoodsStock(conn, lockedItem.getGoodsId(), lockedItem.getQuantity());

			// 3. 주문 내 모든 항목이 취소된 경우 ORDERS 상태도 CANCELLED 전환
			int remainingActive = orderDao.countNonCancelledItemsInOrder(conn, lockedItem.getOrderId());
			if (remainingActive == 0) {
				orderDao.markOrderCancelled(conn, lockedItem.getOrderId());
			}

			conn.commit();

		} catch (Exception e) {
			if (conn != null) {
				try {
					conn.rollback();
				} catch (Exception ex) {
					ex.printStackTrace();
				}
			}
			throw e;
		} finally {
			JDBCClose.close(conn);
		}
	}

	@Override
	public OrderStatVO getOverallOrderSummary() {
		return orderDao.findOverallOrderSummary();
	}

	@Override
	public List<OrderStatVO> getDailyOrderStats() {
		return orderDao.findDailyOrderStats();
	}

	@Override
	public List<OrderStatVO> getMainTagOrderStats() {
		return orderDao.findMainTagOrderStats();
	}

	private int statusStep(String status) {
		if ("PAID".equals(status)) {
			return 1;
		} else if ("PREPARING".equals(status)) {
			return 2;
		} else if ("SHIPPING".equals(status)) {
			return 3;
		} else if ("DELIVERED".equals(status)) {
			return 4;
		}
		return -1;
	}

	private void validateShippingInfo(OrderVO info) {
		if (info == null) {
			throw new IllegalArgumentException("배송지 정보를 입력해주세요.");
		}
		String receiver = (info.getReceiverName() == null) ? "" : info.getReceiverName().trim();
		String phone = (info.getReceiverPhone() == null) ? "" : info.getReceiverPhone().trim();
		String addr = (info.getDeliveryAddress() == null) ? "" : info.getDeliveryAddress().trim();
		String memo = (info.getDeliveryMemo() == null) ? "" : info.getDeliveryMemo().trim();

		if (receiver.isEmpty()) {
			throw new IllegalArgumentException("수령인 성함을 입력해주세요.");
		}
		if (phone.isEmpty()) {
			throw new IllegalArgumentException("수령인 연락처를 입력해주세요.");
		}
		if (addr.isEmpty()) {
			throw new IllegalArgumentException("배송지 주소를 입력해주세요.");
		}

		info.setReceiverName(receiver);
		info.setReceiverPhone(phone);
		info.setDeliveryAddress(addr);
		info.setDeliveryMemo(memo);
	}
}
