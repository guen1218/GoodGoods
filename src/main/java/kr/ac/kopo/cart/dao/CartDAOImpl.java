package kr.ac.kopo.cart.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.cart.vo.CartVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class CartDAOImpl implements CartDAO {

	private static final String BASE_SELECT =
			  "SELECT c.cart_id, c.user_id, c.goods_id, c.quantity, TO_CHAR(c.reg_date, 'YYYY-MM-DD') AS reg_date, "
			+ "       g.seller_id, u.nickname AS seller_nickname, m.tag_name AS main_tag_name, "
			+ "       g.goods_name, g.price, g.stock, g.image_path, g.status AS goods_status "
			+ "  FROM CART c "
			+ "  JOIN GOODS g ON c.goods_id = g.goods_id "
			+ "  JOIN USERS u ON g.seller_id = u.user_id "
			+ "  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ";

	@Override
	public CartVO findByUserAndGoods(int userId, int goodsId) {
		String sql = BASE_SELECT + " WHERE c.user_id = ? AND c.goods_id = ? ";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, goodsId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return mapCart(rs);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public CartVO findByCartIdAndUser(int cartId, int userId) {
		String sql = BASE_SELECT + " WHERE c.cart_id = ? AND c.user_id = ? ";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, cartId);
			pstmt.setInt(2, userId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return mapCart(rs);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public List<CartVO> findCartListByUser(int userId) {
		List<CartVO> list = new ArrayList<>();
		String sql = BASE_SELECT + " WHERE c.user_id = ? ORDER BY c.cart_id DESC ";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(mapCart(rs));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public List<CartVO> findCartListByIdsAndUser(int userId, List<Integer> cartIds) {
		List<CartVO> list = new ArrayList<>();
		if (cartIds == null || cartIds.isEmpty()) {
			return list;
		}

		StringBuilder sql = new StringBuilder(BASE_SELECT);
		sql.append(" WHERE c.user_id = ? AND c.cart_id IN (");
		for (int i = 0; i < cartIds.size(); i++) {
			if (i > 0) {
				sql.append(", ");
			}
			sql.append("?");
		}
		sql.append(") ORDER BY c.cart_id ASC ");

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql.toString());
			pstmt.setInt(1, userId);
			for (int i = 0; i < cartIds.size(); i++) {
				pstmt.setInt(i + 2, cartIds.get(i));
			}
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(mapCart(rs));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public void insertCart(int userId, int goodsId, int quantity) throws Exception {
		String sql = "INSERT INTO CART (cart_id, user_id, goods_id, quantity) VALUES (seq_cart_id.NEXTVAL, ?, ?, ?)";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, goodsId);
			pstmt.setInt(3, quantity);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void updateQuantity(int cartId, int userId, int quantity) throws Exception {
		String sql = "UPDATE CART SET quantity = ? WHERE cart_id = ? AND user_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, quantity);
			pstmt.setInt(2, cartId);
			pstmt.setInt(3, userId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void deleteCartItems(int userId, List<Integer> cartIds) throws Exception {
		if (cartIds == null || cartIds.isEmpty()) {
			return;
		}
		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			deleteCartItemsTx(conn, userId, cartIds);
		} finally {
			JDBCClose.close(conn);
		}
	}

	@Override
	public void deleteCartItemsTx(Connection conn, int userId, List<Integer> cartIds) throws Exception {
		if (cartIds == null || cartIds.isEmpty()) {
			return;
		}
		StringBuilder sql = new StringBuilder("DELETE FROM CART WHERE user_id = ? AND cart_id IN (");
		for (int i = 0; i < cartIds.size(); i++) {
			if (i > 0) {
				sql.append(", ");
			}
			sql.append("?");
		}
		sql.append(")");

		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql.toString());
			pstmt.setInt(1, userId);
			for (int i = 0; i < cartIds.size(); i++) {
				pstmt.setInt(i + 2, cartIds.get(i));
			}
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	private CartVO mapCart(ResultSet rs) throws Exception {
		CartVO vo = new CartVO();
		vo.setCartId(rs.getInt("cart_id"));
		vo.setUserId(rs.getInt("user_id"));
		vo.setGoodsId(rs.getInt("goods_id"));
		vo.setQuantity(rs.getInt("quantity"));
		vo.setRegDate(rs.getString("reg_date"));
		vo.setSellerId(rs.getInt("seller_id"));
		vo.setSellerNickname(rs.getString("seller_nickname"));
		vo.setMainTagName(rs.getString("main_tag_name"));
		vo.setGoodsName(rs.getString("goods_name"));
		vo.setPrice(rs.getInt("price"));
		vo.setStock(rs.getInt("stock"));
		vo.setImagePath(rs.getString("image_path"));
		vo.setGoodsStatus(rs.getString("goods_status"));
		return vo;
	}
}
