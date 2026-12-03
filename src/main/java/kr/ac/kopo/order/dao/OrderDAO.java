package kr.ac.kopo.order.dao;

import java.sql.Connection;
import java.util.List;

import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.order.vo.OrderStatVO;
import kr.ac.kopo.order.vo.OrderVO;

public interface OrderDAO {

	GoodsVO lockGoodsForOrder(Connection conn, int goodsId) throws Exception;

	int nextOrderId(Connection conn) throws Exception;

	void insertOrder(Connection conn, OrderVO order) throws Exception;

	void insertOrderItem(Connection conn, OrderItemVO item) throws Exception;

	void decreaseGoodsStock(Connection conn, int goodsId, int quantity) throws Exception;

	OrderItemVO lockOrderItemWithBuyer(Connection conn, int orderItemId) throws Exception;

	void updateOrderItemStatusTx(Connection conn, int orderItemId, String newStatus) throws Exception;

	void restoreGoodsStock(Connection conn, int goodsId, int quantity) throws Exception;

	int countNonCancelledItemsInOrder(Connection conn, int orderId) throws Exception;

	void markOrderCancelled(Connection conn, int orderId) throws Exception;

	List<OrderVO> findOrdersByBuyer(int buyerId);

	List<OrderItemVO> findOrderItemsByOrderIds(List<Integer> orderIds);

	List<OrderItemVO> findSalesItemsBySeller(int sellerId);

	// 관리자 전체 주문 통계 조회용 (ORDER-004)
	OrderStatVO findOverallOrderSummary();

	List<OrderStatVO> findDailyOrderStats();

	List<OrderStatVO> findMainTagOrderStats();
}
