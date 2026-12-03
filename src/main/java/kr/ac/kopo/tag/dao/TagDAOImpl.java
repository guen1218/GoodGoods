package kr.ac.kopo.tag.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.tag.vo.MainTagVO;
import kr.ac.kopo.tag.vo.SubTagVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class TagDAOImpl implements TagDAO {

	@Override
	public List<MainTagVO> findActiveMainTags() {
		List<MainTagVO> list = new ArrayList<>();
		String sql  = "SELECT main_tag_id, tag_name, use_yn, TO_CHAR(reg_date, 'YYYY-MM-DD') AS reg_date ";
		       sql += "  FROM MAIN_TAGS ";
		       sql += " WHERE use_yn = 'Y' ";
		       sql += " ORDER BY main_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				MainTagVO vo = new MainTagVO();
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setTagName(rs.getString("tag_name"));
				vo.setUseYn(rs.getString("use_yn"));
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

	@Override
	public List<SubTagVO> findActiveSubTags() {
		List<SubTagVO> list = new ArrayList<>();
		String sql  = "SELECT sub_tag_id, tag_name, use_yn, TO_CHAR(reg_date, 'YYYY-MM-DD') AS reg_date ";
		       sql += "  FROM SUB_TAGS ";
		       sql += " WHERE use_yn = 'Y' ";
		       sql += " ORDER BY sub_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				SubTagVO vo = new SubTagVO();
				vo.setSubTagId(rs.getInt("sub_tag_id"));
				vo.setTagName(rs.getString("tag_name"));
				vo.setUseYn(rs.getString("use_yn"));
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

	@Override
	public List<MainTagVO> findAllMainTags() {
		List<MainTagVO> list = new ArrayList<>();
		String sql  = "SELECT m.main_tag_id, m.tag_name, m.use_yn, TO_CHAR(m.reg_date, 'YYYY-MM-DD') AS reg_date, ";
		       sql += "       (SELECT COUNT(*) FROM GOODS g WHERE g.main_tag_id = m.main_tag_id) AS goods_cnt ";
		       sql += "  FROM MAIN_TAGS m ";
		       sql += " ORDER BY m.main_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				MainTagVO vo = new MainTagVO();
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setTagName(rs.getString("tag_name"));
				vo.setUseYn(rs.getString("use_yn"));
				vo.setRegDate(rs.getString("reg_date"));
				vo.setGoodsCount(rs.getInt("goods_cnt"));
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
	public List<SubTagVO> findAllSubTags() {
		List<SubTagVO> list = new ArrayList<>();
		String sql  = "SELECT s.sub_tag_id, s.tag_name, s.use_yn, TO_CHAR(s.reg_date, 'YYYY-MM-DD') AS reg_date, ";
		       sql += "       (SELECT COUNT(*) FROM GOODS_SUB_TAGS gst WHERE gst.sub_tag_id = s.sub_tag_id) AS goods_cnt ";
		       sql += "  FROM SUB_TAGS s ";
		       sql += " ORDER BY s.sub_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				SubTagVO vo = new SubTagVO();
				vo.setSubTagId(rs.getInt("sub_tag_id"));
				vo.setTagName(rs.getString("tag_name"));
				vo.setUseYn(rs.getString("use_yn"));
				vo.setRegDate(rs.getString("reg_date"));
				vo.setGoodsCount(rs.getInt("goods_cnt"));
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
	public boolean isActiveMainTag(Connection conn, int mainTagId) throws Exception {
		String sql = "SELECT COUNT(*) FROM MAIN_TAGS WHERE main_tag_id = ? AND use_yn = 'Y'";
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mainTagId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return rs.getInt(1) > 0;
			}
			return false;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public int countActiveSubTagsByIds(Connection conn, List<Integer> subTagIds) throws Exception {
		if (subTagIds == null || subTagIds.isEmpty()) {
			return 0;
		}
		StringBuilder sb = new StringBuilder();
		sb.append("SELECT COUNT(*) FROM SUB_TAGS WHERE use_yn = 'Y' AND sub_tag_id IN (");
		for (int i = 0; i < subTagIds.size(); i++) {
			if (i > 0) {
				sb.append(", ");
			}
			sb.append("?");
		}
		sb.append(")");

		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sb.toString());
			for (int i = 0; i < subTagIds.size(); i++) {
				pstmt.setInt(i + 1, subTagIds.get(i));
			}
			rs = pstmt.executeQuery();
			return rs.next() ? rs.getInt(1) : 0;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public List<Integer> findBlockedMainTagIdsByUser(int userId) {
		List<Integer> blockedIds = new ArrayList<>();
		String sql  = "SELECT main_tag_id FROM USER_BLOCKED_TAGS WHERE user_id = ? ORDER BY main_tag_id ASC";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return blockedIds;
			}
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				blockedIds.add(rs.getInt("main_tag_id"));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return blockedIds;
	}

	@Override
	public void deleteAllBlockedTagsByUser(Connection conn, int userId) throws Exception {
		String sql = "DELETE FROM USER_BLOCKED_TAGS WHERE user_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void insertBlockedTag(Connection conn, int userId, int mainTagId) throws Exception {
		String sql = "INSERT INTO USER_BLOCKED_TAGS (user_id, main_tag_id) VALUES (?, ?)";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, userId);
			pstmt.setInt(2, mainTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public boolean existsMainTagName(String tagName, int excludeTagId) {
		String sql = "SELECT COUNT(*) FROM MAIN_TAGS WHERE LOWER(tag_name) = LOWER(?) AND main_tag_id != ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setInt(2, excludeTagId);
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
	public boolean existsSubTagName(String tagName, int excludeTagId) {
		String sql = "SELECT COUNT(*) FROM SUB_TAGS WHERE LOWER(tag_name) = LOWER(?) AND sub_tag_id != ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setInt(2, excludeTagId);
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
	public void insertMainTag(String tagName, String useYn) throws Exception {
		String sql = "INSERT INTO MAIN_TAGS (main_tag_id, tag_name, use_yn) VALUES (seq_main_tags_id.NEXTVAL, ?, ?)";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setString(2, useYn);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void updateMainTag(int mainTagId, String tagName, String useYn) throws Exception {
		String sql = "UPDATE MAIN_TAGS SET tag_name = ?, use_yn = ? WHERE main_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setString(2, useYn);
			pstmt.setInt(3, mainTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public int countGoodsByMainTag(int mainTagId) {
		String sql = "SELECT COUNT(*) FROM GOODS WHERE main_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mainTagId);
			rs = pstmt.executeQuery();
			return rs.next() ? rs.getInt(1) : 0;
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return 0;
	}

	@Override
	public void deactivateMainTag(int mainTagId) throws Exception {
		String sql = "UPDATE MAIN_TAGS SET use_yn = 'N' WHERE main_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, mainTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void deleteMainTagPhysically(int mainTagId) throws Exception {
		Connection conn = null;
		PreparedStatement pstmtBlocked = null;
		PreparedStatement pstmtTag = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			pstmtBlocked = conn.prepareStatement("DELETE FROM USER_BLOCKED_TAGS WHERE main_tag_id = ?");
			pstmtBlocked.setInt(1, mainTagId);
			pstmtBlocked.executeUpdate();

			pstmtTag = conn.prepareStatement("DELETE FROM MAIN_TAGS WHERE main_tag_id = ?");
			pstmtTag.setInt(1, mainTagId);
			pstmtTag.executeUpdate();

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
			JDBCClose.close(pstmtTag);
			JDBCClose.close(pstmtBlocked);
			JDBCClose.close(conn);
		}
	}

	@Override
	public void insertSubTag(String tagName, String useYn) throws Exception {
		String sql = "INSERT INTO SUB_TAGS (sub_tag_id, tag_name, use_yn) VALUES (seq_sub_tags_id.NEXTVAL, ?, ?)";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setString(2, useYn);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void updateSubTag(int subTagId, String tagName, String useYn) throws Exception {
		String sql = "UPDATE SUB_TAGS SET tag_name = ?, use_yn = ? WHERE sub_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, tagName);
			pstmt.setString(2, useYn);
			pstmt.setInt(3, subTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public int countGoodsBySubTag(int subTagId) {
		String sql = "SELECT COUNT(*) FROM GOODS_SUB_TAGS WHERE sub_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, subTagId);
			rs = pstmt.executeQuery();
			return rs.next() ? rs.getInt(1) : 0;
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return 0;
	}

	@Override
	public void deactivateSubTag(int subTagId) throws Exception {
		String sql = "UPDATE SUB_TAGS SET use_yn = 'N' WHERE sub_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, subTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public void deleteSubTagPhysically(int subTagId) throws Exception {
		String sql = "DELETE FROM SUB_TAGS WHERE sub_tag_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, subTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}
}
