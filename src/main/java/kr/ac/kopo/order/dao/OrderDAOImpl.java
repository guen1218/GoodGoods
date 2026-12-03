package kr.ac.kopo.order.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.order.vo.OrderStatVO;
import kr.ac.kopo.order.vo.OrderVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class OrderDAOImpl implements OrderDAO {

	@Override
	public GoodsVO lockGoodsForOrder(Connection conn, int goodsId) throws Exception {
		String sql  = "SELECT goods_id, seller_id, goods_name, price, stock, status ";
		       sql += "  FROM GOODS ";
		       sql += " WHERE goods_id = ? ";
		       sql += "   FOR UPDATE ";

		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				GoodsVO vo = new GoodsVO();
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setGoodsName(rs.getString("goods_name"));
				vo.setPrice(rs.getInt("price"));
				vo.setStock(rs.getInt("stock"));
				vo.setStatus(rs.getString("status"));
				return vo;
			}
			return null;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public int nextOrderId(Connection conn) throws Exception {
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement("SELECT seq_orders_id.NEXTVAL FROM dual");
			rs = pstmt.executeQuery();
			rs.next();
			return rs.getInt(1);
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void insertOrder(Connection conn, OrderVO order) throws Exception {
		String sql  = "INSERT INTO ORDERS (order_id, buyer_id, receiver_name, receiver_phone, delivery_address, delivery_memo, total_amount, order_status) ";
		       sql += "VALUES (?, ?, ?, ?, ?, ?, ?, 'ACTIVE')";

		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, order.getOrderId());
			pstmt.setInt(2, order.getBuyerId());
			pstmt.setString(3, order.getReceiverName());
			pstmt.setString(4, order.getReceiverPhone());
			pstmt.setString(5, order.getDeliveryAddress());
			pstmt.setString(6, order.getDeliveryMemo());
			pstmt.setInt(7, order.getTotalAmount());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void insertOrderItem(Connection conn, OrderItemVO item) throws Exception {
		String sql  = "INSERT INTO ORDER_ITEMS (order_item_id, order_id, goods_id, seller_id, quantity, unit_price, item_status) ";
		       sql += "VALUES (seq_order_items_id.NEXTVAL, ?, ?, ?, ?, ?, 'PAID')";

		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, item.getOrderId());
			pstmt.setInt(2, item.getGoodsId());
			pstmt.setInt(3, item.getSellerId());
			pstmt.setInt(4, item.getQuantity());
			pstmt.setInt(5, item.getUnitPrice());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void decreaseGoodsStock(Connection conn, int goodsId, int quantity) throws Exception {
		String sql = "UPDATE GOODS SET stock = stock - ? WHERE goods_id = ? AND stock >= ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, quantity);
			pstmt.setInt(2, goodsId);
			pstmt.setInt(3, quantity);
			int updated = pstmt.executeUpdate();
			if (updated == 0) {
				throw new IllegalStateException("재고 차감 처리 중 재고가 부족하여 주문이 롤백되었습니다.");
			}
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public OrderItemVO lockOrderItemWithBuyer(Connection conn, int orderItemId) throws Exception {
		String sql  = "SELECT oi.order_item_id, oi.order_id, oi.goods_id, oi.seller_id, oi.quantity, ";
		       sql += "       oi.unit_price, oi.item_status, o.buyer_id ";
		       sql += "  FROM ORDER_ITEMS oi ";
		       sql += "  JOIN ORDERS o ON oi.order_id = o.order_id ";
		       sql += " WHERE oi.order_item_id = ? ";
		       sql += "   FOR UPDATE ";

		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, orderItemId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				OrderItemVO vo = new OrderItemVO();
				vo.setOrderItemId(rs.getInt("order_item_id"));
				vo.setOrderId(rs.getInt("order_id"));
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setQuantity(rs.getInt("quantity"));
				vo.setUnitPrice(rs.getInt("unit_price"));
				vo.setItemStatus(rs.getString("item_status"));
				vo.setBuyerId(rs.getInt("buyer_id"));
				return vo;
			}
			return null;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void updateOrderItemStatusTx(Connection conn, int orderItemId, String newStatus) throws Exception {
		String sql = "UPDATE ORDER_ITEMS SET item_status = ? WHERE order_item_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, newStatus);
			pstmt.setInt(2, orderItemId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void restoreGoodsStock(Connection conn, int goodsId, int quantity) throws Exception {
		String sql = "UPDATE GOODS SET stock = stock + ? WHERE goods_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, quantity);
			pstmt.setInt(2, goodsId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public int countNonCancelledItemsInOrder(Connection conn, int orderId) throws Exception {
		String sql = "SELECT COUNT(*) FROM ORDER_ITEMS WHERE order_id = ? AND item_status != 'CANCELLED'";
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, orderId);
			rs = pstmt.executeQuery();
			return rs.next() ? rs.getInt(1) : 0;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void markOrderCancelled(Connection conn, int orderId) throws Exception {
		String sql = "UPDATE ORDERS SET order_status = 'CANCELLED' WHERE order_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, orderId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public List<OrderVO> findOrdersByBuyer(int buyerId) {
		List<OrderVO> list = new ArrayList<>();
		String sql  = "SELECT order_id, buyer_id, receiver_name, receiver_phone, delivery_address, ";
		       sql += "       delivery_memo, total_amount, order_status, TO_CHAR(order_date, 'YYYY-MM-DD HH24:MI') AS order_date ";
		       sql += "  FROM ORDERS ";
		       sql += " WHERE buyer_id = ? ";
		       sql += " ORDER BY order_id DESC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, buyerId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				OrderVO vo = new OrderVO();
				vo.setOrderId(rs.getInt("order_id"));
				vo.setBuyerId(rs.getInt("buyer_id"));
				vo.setReceiverName(rs.getString("receiver_name"));
				vo.setReceiverPhone(rs.getString("receiver_phone"));
				vo.setDeliveryAddress(rs.getString("delivery_address"));
				vo.setDeliveryMemo(rs.getString("delivery_memo"));
				vo.setTotalAmount(rs.getInt("total_amount"));
				vo.setOrderStatus(rs.getString("order_status"));
				vo.setOrderDate(rs.getString("order_date"));
				list.add(vo);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public List<OrderItemVO> findOrderItemsByOrderIds(List<Integer> orderIds) {
		List<OrderItemVO> list = new ArrayList<>();
		if (orderIds == null || orderIds.isEmpty()) {
			return list;
		}

		StringBuilder sql = new StringBuilder();
		sql.append("SELECT oi.order_item_id, oi.order_id, oi.goods_id, oi.seller_id, s.nickname AS seller_nickname, ");
		sql.append("       g.goods_name, g.image_path, m.tag_name AS main_tag_name, ");
		sql.append("       oi.quantity, oi.unit_price, oi.item_status, ");
		sql.append("       (SELECT COUNT(*) FROM REVIEWS r WHERE r.order_item_id = oi.order_item_id) AS review_cnt ");
		sql.append("  FROM ORDER_ITEMS oi ");
		sql.append("  JOIN GOODS g ON oi.goods_id = g.goods_id ");
		sql.append("  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ");
		sql.append("  JOIN USERS s ON oi.seller_id = s.user_id ");
		sql.append(" WHERE oi.order_id IN (");
		for (int i = 0; i < orderIds.size(); i++) {
			if (i > 0) {
				sql.append(", ");
			}
			sql.append("?");
		}
		sql.append(") ORDER BY oi.order_item_id ASC");

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql.toString());
			for (int i = 0; i < orderIds.size(); i++) {
				pstmt.setInt(i + 1, orderIds.get(i));
			}
			rs = pstmt.executeQuery();
			while (rs.next()) {
				OrderItemVO item = new OrderItemVO();
				item.setOrderItemId(rs.getInt("order_item_id"));
				item.setOrderId(rs.getInt("order_id"));
				item.setGoodsId(rs.getInt("goods_id"));
				item.setSellerId(rs.getInt("seller_id"));
				item.setSellerNickname(rs.getString("seller_nickname"));
				item.setGoodsName(rs.getString("goods_name"));
				item.setImagePath(rs.getString("image_path"));
				item.setMainTagName(rs.getString("main_tag_name"));
				item.setQuantity(rs.getInt("quantity"));
				item.setUnitPrice(rs.getInt("unit_price"));
				item.setItemStatus(rs.getString("item_status"));
				item.setReviewWritten(rs.getInt("review_cnt") > 0);
				list.add(item);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public List<OrderItemVO> findSalesItemsBySeller(int sellerId) {
		List<OrderItemVO> list = new ArrayList<>();
		String sql  = "SELECT oi.order_item_id, oi.order_id, oi.goods_id, oi.seller_id, ";
		       sql += "       o.buyer_id, b.nickname AS buyer_nickname, ";
		       sql += "       g.goods_name, g.image_path, m.tag_name AS main_tag_name, ";
		       sql += "       oi.quantity, oi.unit_price, oi.item_status, ";
		       sql += "       o.receiver_name, o.receiver_phone, o.delivery_address, o.delivery_memo, ";
		       sql += "       TO_CHAR(o.order_date, 'YYYY-MM-DD HH24:MI') AS order_date ";
		       sql += "  FROM ORDER_ITEMS oi ";
		       sql += "  JOIN ORDERS o ON oi.order_id = o.order_id ";
		       sql += "  JOIN GOODS g ON oi.goods_id = g.goods_id ";
		       sql += "  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ";
		       sql += "  JOIN USERS b ON o.buyer_id = b.user_id ";
		       sql += " WHERE oi.seller_id = ? ";
		       sql += " ORDER BY oi.order_item_id DESC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, sellerId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				OrderItemVO item = new OrderItemVO();
				item.setOrderItemId(rs.getInt("order_item_id"));
				item.setOrderId(rs.getInt("order_id"));
				item.setGoodsId(rs.getInt("goods_id"));
				item.setSellerId(rs.getInt("seller_id"));
				item.setBuyerId(rs.getInt("buyer_id"));
				item.setBuyerNickname(rs.getString("buyer_nickname"));
				item.setGoodsName(rs.getString("goods_name"));
				item.setImagePath(rs.getString("image_path"));
				item.setMainTagName(rs.getString("main_tag_name"));
				item.setQuantity(rs.getInt("quantity"));
				item.setUnitPrice(rs.getInt("unit_price"));
				item.setItemStatus(rs.getString("item_status"));
				item.setReceiverName(rs.getString("receiver_name"));
				item.setReceiverPhone(rs.getString("receiver_phone"));
				item.setDeliveryAddress(rs.getString("delivery_address"));
				item.setDeliveryMemo(rs.getString("delivery_memo"));
				item.setOrderDate(rs.getString("order_date"));
				list.add(item);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public OrderStatVO findOverallOrderSummary() {
		String sql  = "SELECT COUNT(DISTINCT o.order_id) AS order_cnt, ";
		       sql += "       NVL(SUM(oi.quantity * oi.unit_price), 0) AS sales_amt ";
		       sql += "  FROM ORDERS o ";
		       sql += "  JOIN ORDER_ITEMS oi ON o.order_id = oi.order_id ";
		       sql += " WHERE oi.item_status != 'CANCELLED' ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return new OrderStatVO("TOTAL", rs.getInt("order_cnt"), rs.getLong("sales_amt"));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return new OrderStatVO("TOTAL", 0, 0L);
	}

	@Override
	public List<OrderStatVO> findDailyOrderStats() {
		List<OrderStatVO> list = new ArrayList<>();
		String sql  = "SELECT TO_CHAR(o.order_date, 'YYYY-MM-DD') AS stat_label, ";
		       sql += "       COUNT(DISTINCT o.order_id) AS order_cnt, ";
		       sql += "       NVL(SUM(oi.quantity * oi.unit_price), 0) AS sales_amt ";
		       sql += "  FROM ORDERS o ";
		       sql += "  JOIN ORDER_ITEMS oi ON o.order_id = oi.order_id ";
		       sql += " WHERE oi.item_status != 'CANCELLED' ";
		       sql += " GROUP BY TO_CHAR(o.order_date, 'YYYY-MM-DD') ";
		       sql += " ORDER BY stat_label DESC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(new OrderStatVO(rs.getString("stat_label"), rs.getInt("order_cnt"), rs.getLong("sales_amt")));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public List<OrderStatVO> findMainTagOrderStats() {
		List<OrderStatVO> list = new ArrayList<>();
		String sql  = "SELECT m.tag_name AS stat_label, ";
		       sql += "       COUNT(oi.order_item_id) AS order_cnt, ";
		       sql += "       NVL(SUM(oi.quantity * oi.unit_price), 0) AS sales_amt ";
		       sql += "  FROM MAIN_TAGS m ";
		       sql += "  LEFT JOIN GOODS g ON m.main_tag_id = g.main_tag_id ";
		       sql += "  LEFT JOIN ORDER_ITEMS oi ON g.goods_id = oi.goods_id AND oi.item_status != 'CANCELLED' ";
		       sql += " GROUP BY m.main_tag_id, m.tag_name ";
		       sql += " ORDER BY sales_amt DESC, m.main_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(new OrderStatVO(rs.getString("stat_label"), rs.getInt("order_cnt"), rs.getLong("sales_amt")));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}
}
