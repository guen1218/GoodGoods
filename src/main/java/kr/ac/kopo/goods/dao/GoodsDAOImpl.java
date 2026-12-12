package kr.ac.kopo.goods.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.vo.SubTagVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class GoodsDAOImpl implements GoodsDAO {

	@Override
	public int countGoods(GoodsSearchVO searchVO) {
		List<Object> params = new ArrayList<>();
		StringBuilder sql = new StringBuilder();
		sql.append("SELECT COUNT(*) ");
		sql.append("  FROM GOODS g ");
		sql.append("  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ");
		sql.append("  JOIN USERS u ON g.seller_id = u.user_id ");
		appendSearchWhere(sql, params, searchVO);

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return 0;
			}
			pstmt = conn.prepareStatement(sql.toString());
			bindParams(pstmt, params);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return rs.getInt(1);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return 0;
	}

	@Override
	public List<GoodsVO> findGoodsList(GoodsSearchVO searchVO) {
		List<GoodsVO> list = new ArrayList<>();
		List<Object> params = new ArrayList<>();

		StringBuilder sql = new StringBuilder();
		sql.append("SELECT g.goods_id, g.seller_id, u.login_id AS seller_login_id, u.nickname AS seller_nickname, ");
		sql.append("       g.main_tag_id, m.tag_name AS main_tag_name, g.goods_name, g.price, g.stock, ");
		sql.append("       g.image_path, g.status, g.view_cnt, TO_CHAR(g.reg_date, 'YYYY-MM-DD') AS reg_date, ");
		sql.append("       NVL((SELECT ROUND(AVG(r.rating), 1) FROM REVIEWS r WHERE r.goods_id = g.goods_id), 0) AS avg_rating, ");
		sql.append("       (SELECT COUNT(*) FROM REVIEWS r WHERE r.goods_id = g.goods_id) AS review_cnt ");
		sql.append("  FROM GOODS g ");
		sql.append("  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ");
		sql.append("  JOIN USERS u ON g.seller_id = u.user_id ");
		appendSearchWhere(sql, params, searchVO);

		String sort = searchVO.getSort();
		if ("price_asc".equals(sort)) {
			sql.append(" ORDER BY g.price ASC, g.goods_id DESC ");
		} else if ("price_desc".equals(sort)) {
			sql.append(" ORDER BY g.price DESC, g.goods_id DESC ");
		} else if ("popular".equals(sort)) {
			sql.append(" ORDER BY CASE WHEN g.stock > 0 THEN 1 ELSE 0 END DESC, g.view_cnt DESC, avg_rating DESC, g.goods_id DESC ");
		} else {
			sql.append(" ORDER BY g.goods_id DESC ");
		}

		sql.append(" OFFSET ? ROWS FETCH NEXT ? ROWS ONLY ");
		params.add(searchVO.getOffset());
		params.add(searchVO.getPageSize());

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql.toString());
			bindParams(pstmt, params);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				GoodsVO vo = new GoodsVO();
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setSellerLoginId(rs.getString("seller_login_id"));
				vo.setSellerNickname(rs.getString("seller_nickname"));
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setMainTagName(rs.getString("main_tag_name"));
				vo.setGoodsName(rs.getString("goods_name"));
				vo.setPrice(rs.getInt("price"));
				vo.setStock(rs.getInt("stock"));
				vo.setImagePath(rs.getString("image_path"));
				vo.setStatus(rs.getString("status"));
				vo.setViewCnt(rs.getInt("view_cnt"));
				vo.setRegDate(rs.getString("reg_date"));
				vo.setAvgRating(rs.getDouble("avg_rating"));
				vo.setReviewCount(rs.getInt("review_cnt"));
				list.add(vo);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	private void appendSearchWhere(StringBuilder sql, List<Object> params, GoodsSearchVO searchVO) {
		// 판매 중지(STOPPED) 및 관리자 블라인드(BLIND) 제외 (GOODS-001, GOODS-004)
		sql.append(" WHERE g.status = 'ON_SALE' ");

		// 사용자의 차단 대표태그 SQL 단계 원천 제외 (GOODS-001, TAG-002, TAG-003)
		List<Integer> blockedIds = searchVO.getBlockedMainTagIds();
		if (blockedIds != null && !blockedIds.isEmpty()) {
			sql.append(" AND g.main_tag_id NOT IN (");
			for (int i = 0; i < blockedIds.size(); i++) {
				if (i > 0) {
					sql.append(", ");
				}
				sql.append("?");
				params.add(blockedIds.get(i));
			}
			sql.append(") ");
		}

		// 대표태그 단일 필터
		if (searchVO.getMainTagId() != null && searchVO.getMainTagId() > 0) {
			sql.append(" AND g.main_tag_id = ? ");
			params.add(searchVO.getMainTagId());
		}

		// 서브태그 다중 체크박스 필터
		List<Integer> subIds = searchVO.getSubTagIds();
		if (subIds != null && !subIds.isEmpty()) {
			sql.append(" AND EXISTS (SELECT 1 FROM GOODS_SUB_TAGS gst WHERE gst.goods_id = g.goods_id AND gst.sub_tag_id IN (");
			for (int i = 0; i < subIds.size(); i++) {
				if (i > 0) {
					sql.append(", ");
				}
				sql.append("?");
				params.add(subIds.get(i));
			}
			sql.append(")) ");
		}

		// 상품명 키워드 검색
		if (searchVO.getKeyword() != null && !searchVO.getKeyword().trim().isEmpty()) {
			sql.append(" AND LOWER(g.goods_name) LIKE '%' || LOWER(?) || '%' ");
			params.add(searchVO.getKeyword().trim());
		}
	}

	private void bindParams(PreparedStatement pstmt, List<Object> params) throws Exception {
		for (int i = 0; i < params.size(); i++) {
			Object val = params.get(i);
			if (val instanceof Integer) {
				pstmt.setInt(i + 1, (Integer) val);
			} else {
				pstmt.setString(i + 1, String.valueOf(val));
			}
		}
	}

	@Override
	public Map<Integer, List<SubTagVO>> findSubTagsByGoodsIds(List<Integer> goodsIds) {
		Map<Integer, List<SubTagVO>> map = new HashMap<>();
		if (goodsIds == null || goodsIds.isEmpty()) {
			return map;
		}

		StringBuilder sql = new StringBuilder();
		sql.append("SELECT gst.goods_id, s.sub_tag_id, s.tag_name, s.use_yn ");
		sql.append("  FROM GOODS_SUB_TAGS gst ");
		sql.append("  JOIN SUB_TAGS s ON gst.sub_tag_id = s.sub_tag_id ");
		sql.append(" WHERE gst.goods_id IN (");
		for (int i = 0; i < goodsIds.size(); i++) {
			if (i > 0) {
				sql.append(", ");
			}
			sql.append("?");
		}
		sql.append(") ORDER BY s.sub_tag_id ASC");

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return map;
			}
			pstmt = conn.prepareStatement(sql.toString());
			for (int i = 0; i < goodsIds.size(); i++) {
				pstmt.setInt(i + 1, goodsIds.get(i));
			}
			rs = pstmt.executeQuery();
			while (rs.next()) {
				int gId = rs.getInt("goods_id");
				SubTagVO st = new SubTagVO(rs.getInt("sub_tag_id"), rs.getString("tag_name"), rs.getString("use_yn"));
				map.computeIfAbsent(gId, k -> new ArrayList<>()).add(st);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return map;
	}

	@Override
	public void incrementViewCount(int goodsId) {
		String sql = "UPDATE GOODS SET view_cnt = view_cnt + 1 WHERE goods_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public GoodsVO findById(int goodsId) {
		String sql  = "SELECT g.goods_id, g.seller_id, u.login_id AS seller_login_id, u.nickname AS seller_nickname, ";
		       sql += "       g.main_tag_id, m.tag_name AS main_tag_name, g.goods_name, g.description, ";
		       sql += "       g.price, g.stock, g.image_path, g.orig_image_name, g.status, g.view_cnt, ";
		       sql += "       TO_CHAR(g.reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date, ";
		       sql += "       NVL((SELECT ROUND(AVG(r.rating), 1) FROM REVIEWS r WHERE r.goods_id = g.goods_id), 0) AS avg_rating, ";
		       sql += "       (SELECT COUNT(*) FROM REVIEWS r WHERE r.goods_id = g.goods_id) AS review_cnt, ";
		       sql += "       (SELECT COUNT(*) FROM WISHLIST w WHERE w.goods_id = g.goods_id) AS wish_cnt ";
		       sql += "  FROM GOODS g ";
		       sql += "  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ";
		       sql += "  JOIN USERS u ON g.seller_id = u.user_id ";
		       sql += " WHERE g.goods_id = ? ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				GoodsVO vo = new GoodsVO();
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setSellerLoginId(rs.getString("seller_login_id"));
				vo.setSellerNickname(rs.getString("seller_nickname"));
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setMainTagName(rs.getString("main_tag_name"));
				vo.setGoodsName(rs.getString("goods_name"));
				vo.setDescription(rs.getString("description"));
				vo.setPrice(rs.getInt("price"));
				vo.setStock(rs.getInt("stock"));
				vo.setImagePath(rs.getString("image_path"));
				vo.setOrigImageName(rs.getString("orig_image_name"));
				vo.setStatus(rs.getString("status"));
				vo.setViewCnt(rs.getInt("view_cnt"));
				vo.setRegDate(rs.getString("reg_date"));
				vo.setAvgRating(rs.getDouble("avg_rating"));
				vo.setReviewCount(rs.getInt("review_cnt"));
				vo.setWishCount(rs.getInt("wish_cnt"));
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
	public List<SubTagVO> findSubTagsByGoodsId(int goodsId) {
		List<SubTagVO> list = new ArrayList<>();
		String sql  = "SELECT s.sub_tag_id, s.tag_name, s.use_yn ";
		       sql += "  FROM GOODS_SUB_TAGS gst ";
		       sql += "  JOIN SUB_TAGS s ON gst.sub_tag_id = s.sub_tag_id ";
		       sql += " WHERE gst.goods_id = ? ";
		       sql += " ORDER BY s.sub_tag_id ASC ";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;

		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(new SubTagVO(rs.getInt("sub_tag_id"), rs.getString("tag_name"), rs.getString("use_yn")));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public int nextGoodsId(Connection conn) throws Exception {
		String sql = "SELECT seq_goods_id.NEXTVAL FROM dual";
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			rs = pstmt.executeQuery();
			rs.next();
			return rs.getInt(1);
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void insertGoods(Connection conn, GoodsVO goods) throws Exception {
		String sql  = "INSERT INTO GOODS (goods_id, seller_id, main_tag_id, goods_name, description, price, stock, image_path, orig_image_name, status) ";
		       sql += "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'ON_SALE')";

		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goods.getGoodsId());
			pstmt.setInt(2, goods.getSellerId());
			pstmt.setInt(3, goods.getMainTagId());
			pstmt.setString(4, goods.getGoodsName());
			pstmt.setString(5, goods.getDescription());
			pstmt.setInt(6, goods.getPrice());
			pstmt.setInt(7, goods.getStock());
			pstmt.setString(8, goods.getImagePath());
			pstmt.setString(9, goods.getOrigImageName());
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void insertGoodsSubTag(Connection conn, int goodsId, int subTagId) throws Exception {
		String sql = "INSERT INTO GOODS_SUB_TAGS (goods_id, sub_tag_id) VALUES (?, ?)";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			pstmt.setInt(2, subTagId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void updateGoods(Connection conn, GoodsVO goods) throws Exception {
		String sql  = "UPDATE GOODS ";
		       sql += "   SET main_tag_id = ?, goods_name = ?, description = ?, price = ?, stock = ?, ";
		       sql += "       image_path = ?, orig_image_name = ? ";
		       sql += " WHERE goods_id = ? AND seller_id = ? ";

		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goods.getMainTagId());
			pstmt.setString(2, goods.getGoodsName());
			pstmt.setString(3, goods.getDescription());
			pstmt.setInt(4, goods.getPrice());
			pstmt.setInt(5, goods.getStock());
			pstmt.setString(6, goods.getImagePath());
			pstmt.setString(7, goods.getOrigImageName());
			pstmt.setInt(8, goods.getGoodsId());
			pstmt.setInt(9, goods.getSellerId());
			int updated = pstmt.executeUpdate();
			if (updated == 0) {
				throw new SecurityException("본인이 등록한 굿즈만 수정할 수 있습니다.");
			}
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public void deleteGoodsSubTags(Connection conn, int goodsId) throws Exception {
		String sql = "DELETE FROM GOODS_SUB_TAGS WHERE goods_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public boolean hasOrderHistory(Connection conn, int goodsId) throws Exception {
		String sql = "SELECT COUNT(*) FROM ORDER_ITEMS WHERE goods_id = ?";
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			rs = pstmt.executeQuery();
			return rs.next() && rs.getInt(1) > 0;
		} finally {
			JDBCClose.close(pstmt, rs);
		}
	}

	@Override
	public void stopGoods(Connection conn, int goodsId) throws Exception {
		PreparedStatement pstmtStop = null;
		PreparedStatement pstmtCart = null;
		try {
			pstmtStop = conn.prepareStatement("UPDATE GOODS SET status = 'STOPPED' WHERE goods_id = ?");
			pstmtStop.setInt(1, goodsId);
			pstmtStop.executeUpdate();

			pstmtCart = conn.prepareStatement("DELETE FROM CART WHERE goods_id = ?");
			pstmtCart.setInt(1, goodsId);
			pstmtCart.executeUpdate();
		} finally {
			JDBCClose.close(pstmtCart);
			JDBCClose.close(pstmtStop);
		}
	}

	@Override
	public void deleteGoodsPhysically(Connection conn, int goodsId) throws Exception {
		String sql = "DELETE FROM GOODS WHERE goods_id = ?";
		PreparedStatement pstmt = null;
		try {
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, goodsId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(pstmt);
		}
	}

	@Override
	public List<GoodsVO> findAllGoodsForAdmin(String keyword, String statusFilter) {
		List<GoodsVO> list = new ArrayList<>();
		List<String> params = new ArrayList<>();

		StringBuilder sql = new StringBuilder();
		sql.append("SELECT g.goods_id, g.seller_id, u.login_id AS seller_login_id, u.nickname AS seller_nickname, ");
		sql.append("       g.main_tag_id, m.tag_name AS main_tag_name, g.goods_name, g.price, g.stock, ");
		sql.append("       g.image_path, g.status, g.view_cnt, TO_CHAR(g.reg_date, 'YYYY-MM-DD HH24:MI') AS reg_date ");
		sql.append("  FROM GOODS g ");
		sql.append("  JOIN MAIN_TAGS m ON g.main_tag_id = m.main_tag_id ");
		sql.append("  JOIN USERS u ON g.seller_id = u.user_id ");
		sql.append(" WHERE 1 = 1 ");

		if (keyword != null && !keyword.trim().isEmpty()) {
			sql.append(" AND (LOWER(g.goods_name) LIKE '%' || LOWER(?) || '%' OR LOWER(u.nickname) LIKE '%' || LOWER(?) || '%') ");
			params.add(keyword.trim());
			params.add(keyword.trim());
		}
		if (statusFilter != null && !statusFilter.trim().isEmpty()) {
			sql.append(" AND g.status = ? ");
			params.add(statusFilter.trim());
		}
		sql.append(" ORDER BY g.goods_id DESC ");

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
				GoodsVO vo = new GoodsVO();
				vo.setGoodsId(rs.getInt("goods_id"));
				vo.setSellerId(rs.getInt("seller_id"));
				vo.setSellerLoginId(rs.getString("seller_login_id"));
				vo.setSellerNickname(rs.getString("seller_nickname"));
				vo.setMainTagId(rs.getInt("main_tag_id"));
				vo.setMainTagName(rs.getString("main_tag_name"));
				vo.setGoodsName(rs.getString("goods_name"));
				vo.setPrice(rs.getInt("price"));
				vo.setStock(rs.getInt("stock"));
				vo.setImagePath(rs.getString("image_path"));
				vo.setStatus(rs.getString("status"));
				vo.setViewCnt(rs.getInt("view_cnt"));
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
	public void updateGoodsStatusByAdmin(int goodsId, String status) throws Exception {
		Connection conn = null;
		PreparedStatement pstmtGoods = null;
		PreparedStatement pstmtCart = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			pstmtGoods = conn.prepareStatement("UPDATE GOODS SET status = ? WHERE goods_id = ?");
			pstmtGoods.setString(1, status);
			pstmtGoods.setInt(2, goodsId);
			pstmtGoods.executeUpdate();

			if ("BLIND".equals(status)) {
				pstmtCart = conn.prepareStatement("DELETE FROM CART WHERE goods_id = ?");
				pstmtCart.setInt(1, goodsId);
				pstmtCart.executeUpdate();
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
			JDBCClose.close(pstmtCart);
			JDBCClose.close(pstmtGoods);
			JDBCClose.close(conn);
		}
	}
}
