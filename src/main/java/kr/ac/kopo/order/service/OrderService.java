package kr.ac.kopo.order.service;

import java.util.List;

import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.order.vo.OrderStatVO;
import kr.ac.kopo.order.vo.OrderVO;

public interface OrderService {

	int placeDirectOrder(int buyerId, int goodsId, int quantity, OrderVO shippingInfo) throws Exception;

	int placeCartOrder(int buyerId, List<Integer> cartIds, OrderVO shippingInfo) throws Exception;

	List<OrderVO> getBuyerOrderList(int buyerId);

	List<OrderItemVO> getSellerOrderItems(int sellerId);

	void updateDeliveryStatus(int sellerId, int orderItemId, String nextStatus) throws Exception;

	void cancelOrderItem(int actorUserId, int orderItemId) throws Exception;

	OrderStatVO getOverallOrderSummary();

	List<OrderStatVO> getDailyOrderStats();

	List<OrderStatVO> getMainTagOrderStats();
}
