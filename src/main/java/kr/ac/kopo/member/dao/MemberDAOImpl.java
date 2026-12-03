package kr.ac.kopo.member.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class MemberDAOImpl implements MemberDAO {

	@Override
	public boolean existsByLoginId(String loginId) {
		String sql = "SELECT COUNT(*) FROM USERS WHERE login_id = ?";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, loginId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return rs.getInt(1) > 0;
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return false;
	}

	@Override
	public void insertMember(MemberVO member) throws Exception {
		String sql  = "INSERT INTO USERS (user_id, login_id, password, salt, nickname, email, phone, address, role, status) ";
		       sql += "VALUES (seq_users_id.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, 'USER', 'ACTIVE')";

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, member.getLoginId());
			pstmt.setString(2, member.getPassword());
			pstmt.setString(3, member.getSalt());
			pstmt.setString(4, member.getNickname());
			pstmt.setString(5, member.getEmail());
			pstmt.setString(6, member.getPhone());
			pstmt.setString(7, member.getAddress());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public MemberVO findByLoginId(String loginId) {
		String sql  = "SELECT user_id, login_id, password, salt, nickname, email, phone, address, role, status, ";
		       sql += "       TO_CHAR(reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date ";
		       sql += "  FROM USERS ";
		       sql += " WHERE login_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, loginId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return mapMember(rs);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public MemberVO findByUserId(int userId) {
		String sql  = "SELECT user_id, login_id, password, salt, nickname, email, phone, address, role, status, ";
		       sql += "       TO_CHAR(reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date ";
		       sql += "  FROM USERS ";
		       sql += " WHERE user_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return mapMember(rs);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public void updateMemberInfo(MemberVO member) throws Exception {
		String sql  = "UPDATE USERS ";
		       sql += "   SET nickname = ?, email = ?, phone = ?, address = ? ";
		       sql += " WHERE user_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, member.getNickname());
			pstmt.setString(2, member.getEmail());
			pstmt.setString(3, member.getPhone());
			pstmt.setString(4, member.getAddress());
			pstmt.setInt(5, member.getUserId());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void updateMemberInfoWithPassword(MemberVO member) throws Exception {
		String sql  = "UPDATE USERS ";
		       sql += "   SET password = ?, salt = ?, nickname = ?, email = ?, phone = ?, address = ? ";
		       sql += " WHERE user_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, member.getPassword());
			pstmt.setString(2, member.getSalt());
			pstmt.setString(3, member.getNickname());
			pstmt.setString(4, member.getEmail());
			pstmt.setString(5, member.getPhone());
			pstmt.setString(6, member.getAddress());
			pstmt.setInt(7, member.getUserId());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public int countActiveTransactionsByUser(Connection conn, int userId) throws Exception {
		String sql  = "SELECT COUNT(*) ";
		       sql += "  FROM ORDER_ITEMS oi ";
		       sql += "  JOIN ORDERS o ON oi.order_id = o.order_id ";
		       sql += " WHERE (o.buyer_id = ? OR oi.seller_id = ?) ";
		       sql += "   AND oi.item_status IN ('PAID', 'PREPARING', 'SHIPPING') ";

		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, userId);
			rs = pstmt.executeQuery();
			return rs.next() ? rs.getInt(1) : 0;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void withdrawMember(Connection conn, int userId) throws Exception {
		PreparedStatement pstmtUser = null;
		PreparedStatement pstmtGoods = null;
		PreparedStatement pstmtCart = null;

		try {
			// 1. 회원 상태를 WITHDRAWN(탈퇴)으로 논리 삭제 처리
			pstmtUser = conn.prepareStatement("UPDATE USERS SET status = 'WITHDRAWN' WHERE user_id = ?");
			pstmtUser.setInt(1, userId);
			pstmtUser.executeUpdate();

			// 2. 해당 회원이 판매 중인 굿즈를 판매 중단(STOPPED) 처리하여 신규 주문 차단
			pstmtGoods = conn.prepareStatement("UPDATE GOODS SET status = 'STOPPED' WHERE seller_id = ? AND status = 'ON_SALE'");
			pstmtGoods.setInt(1, userId);
			pstmtGoods.executeUpdate();

			// 3. 장바구니 비우기
			pstmtCart = conn.prepareStatement("DELETE FROM CART WHERE user_id = ?");
			pstmtCart.setInt(1, userId);
			pstmtCart.executeUpdate();
		} finally {
			JDBCClose.close(pstmtCart);
			JDBCClose.close(pstmtGoods);
			JDBCClose.close(pstmtUser);
		}
	}

	@Override
	public List<MemberVO> findMembersForAdmin(String keyword, String statusFilter) {
		List<MemberVO> list = new ArrayList<>();
		List<String> params = new ArrayList<>();

		StringBuilder sql = new StringBuilder();
		sql.append("SELECT user_id, login_id, password, salt, nickname, email, phone, address, role, status, ");
		sql.append("       TO_CHAR(reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date ");
		sql.append("  FROM USERS WHERE 1 = 1 ");

		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append(" AND (LOWER(login_id) LIKE '%' || LOWER(?) || '%' OR LOWER(nickname) LIKE '%' || LOWER(?) || '%') ");
			params.add(keyword.trim());
			params.add(keyword.trim());
		}
		if (statusFilter != null && !statusFilter.trim().isEmpty()) {
			sql.append(" AND status = ? ");
			params.add(statusFilter.trim());
		}
		sql.append(" ORDER BY user_id DESC ");

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql.toString());
			for (int i = 0; i < params.size(); i++) {
				pstmt.setString(i + 1, params.get(i));
			}
			rs = pstmt.executeQuery();
			while (rs.next()) {
				MemberVO vo = mapMember(rs);
				vo.setPassword(null);
				vo.setSalt(null);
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
	public void updateMemberStatus(int userId, String status) throws Exception {
		String sql = "UPDATE USERS SET status = ? WHERE user_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			pstmt.setInt(2, userId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	private MemberVO mapMember(ResultSet rs) throws Exception {
		MemberVO vo = new MemberVO();
		vo.setUserId(rs.getInt("user_id"));
		vo.setLoginId(rs.getString("login_id"));
		vo.setPassword(rs.getString("password"));
		vo.setSalt(rs.getString("salt"));
		vo.setNickname(rs.getString("nickname"));
		vo.setEmail(rs.getString("email"));
		vo.setPhone(rs.getString("phone"));
		vo.setAddress(rs.getString("address"));
		vo.setRole(rs.getString("role"));
		vo.setStatus(rs.getString("status"));
		vo.setRegDate(rs.getString("reg_date"));
		return vo;
	}
}
