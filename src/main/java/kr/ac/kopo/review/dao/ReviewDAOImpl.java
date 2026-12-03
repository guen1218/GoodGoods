package kr.ac.kopo.review.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.order.vo.OrderItemVO;
import kr.ac.kopo.review.vo.ReviewVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class ReviewDAOImpl implements ReviewDAO {

	@Override
	public OrderItemVO findOrderItemForReview(int orderItemId) {
		String sql  = "SELECT oi.order_item_id, oi.order_id, oi.goods_id, oi.item_status, o.buyer_id, ";
		       sql += "       (SELECT COUNT(*) FROM REVIEWS r WHERE r.order_item_id = oi.order_item_id) AS review_cnt ";
		       sql += "  FROM ORDER_ITEMS oi ";
		       sql += "  JOIN ORDERS o ON oi.order_id = o.order_id ";
		       sql += " WHERE oi.order_item_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, orderItemId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				OrderItemVO vo = new OrderItemVO();
				vo.setOrderItemId(rs.getInt("order_item_id"));
				vo.setOrderId(rs.getInt("order_id"));
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setItemStatus(rs.getString("item_status"));
				vo.setBuyerId(rs.getInt("buyer_id"));
				vo.setReviewWritten(rs.getInt("review_cnt") > 0);
				return vo;
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public void insertReview(ReviewVO review) throws Exception {
		String sql  = "INSERT INTO REVIEWS (review_id, order_item_id, goods_id, writer_id, rating, content) ";
		       sql += "VALUES (seq_reviews_id.NEXTVAL, ?, ?, ?, ?, ?)";

		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, review.getOrderItemId());
			pstmt.setInt(2, review.getGoodsId());
			pstmt.setInt(3, review.getWriterId());
			pstmt.setInt(4, review.getRating());
			pstmt.setString(5, review.getContent());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public List<ReviewVO> findReviewsByGoodsId(int goodsId) {
		List<ReviewVO> list = new ArrayList<>();
		String sql  = "SELECT r.review_id, r.order_item_id, r.goods_id, r.writer_id, u.nickname AS writer_nickname, ";
		       sql += "       r.rating, r.content, TO_CHAR(r.reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date ";
		       sql += "  FROM REVIEWS r ";
		       sql += "  JOIN USERS u ON r.writer_id = u.user_id ";
		       sql += " WHERE r.goods_id = ? ";
		       sql += " ORDER BY r.review_id DESC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				ReviewVO vo = new ReviewVO();
				vo.setReviewId(rs.getInt("review_id"));
				vo.setOrderItemId(rs.getInt("order_item_id"));
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setWriterId(rs.getInt("writer_id"));
				vo.setWriterNickname(rs.getString("writer_nickname"));
				vo.setRating(rs.getInt("rating"));
				vo.setContent(rs.getString("content"));
				vo.setRegDate(rs.getString("reg_date"));
				list.add(vo);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}
}
