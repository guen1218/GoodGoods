package kr.ac.kopo.wishlist.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class WishlistDAOImpl implements WishlistDAO {

	@Override
	public boolean exists(int userId, int goodsId) {
		String sql = "SELECT COUNT(*) FROM WISHLIST WHERE user_id = ? AND goods_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, goodsId);
			rs = pstmt.executeQuery();
			return rs.next() && rs.getInt(1) > 0;
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return false;
	}

	@Override
	public void insert(int userId, int goodsId) throws Exception {
		String sql = "INSERT INTO WISHLIST (user_id, goods_id) VALUES (?, ?)";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, goodsId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void delete(int userId, int goodsId) throws Exception {
		String sql = "DELETE FROM WISHLIST WHERE user_id = ? AND goods_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, goodsId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public List<GoodsVO> findWishedGoodsByUser(int userId) {
		List<GoodsVO> list = new ArrayList<>();
		String sql  = "SELECT g.goods_id, g.seller_id, u.nickname AS seller_nickname, ";
		       sql += "       g.main_tag_id, m.tag_name AS main_tag_name, g.goods_name, g.price, ";
		       sql += "       g.stock, g.image_path, g.status, TO_CHAR(w.reg_date, 'YYYY-MM-DD') AS reg_date ";
		       sql += "  FROM WISHLIST w ";
		       sql += "  JOIN GOODS g ON w.goods_id = g.goods_id ";
		       sql += "  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ";
		       sql += "  JOIN USERS u ON g.seller_id = u.user_id ";
		       sql += " WHERE w.user_id = ? ";
		       sql += "   AND g.status != 'BLIND' ";
		       sql += " ORDER BY w.reg_date DESC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				GoodsVO vo = new GoodsVO();
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setSellerNickname(rs.getString("seller_nickname"));
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setMainTagName(rs.getString("main_tag_name"));
				vo.setGoodsName(rs.getString("goods_name"));
				vo.setPrice(rs.getInt("price"));
				vo.setStock(rs.getInt("stock"));
				vo.setImagePath(rs.getString("image_path"));
				vo.setStatus(rs.getString("status"));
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
