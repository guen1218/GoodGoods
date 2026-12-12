package kr.ac.kopo.goods.service;

import java.sql.Connection;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;

import kr.ac.kopo.goods.dao.GoodsDAO;
import kr.ac.kopo.goods.dao.GoodsDAOImpl;
import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.dao.TagDAO;
import kr.ac.kopo.tag.dao.TagDAOImpl;
import kr.ac.kopo.tag.vo.SubTagVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class GoodsServiceImpl implements GoodsService {

	private final GoodsDAO goodsDao;
	private final TagDAO tagDao;

	public GoodsServiceImpl() {
		this.goodsDao = new GoodsDAOImpl();
		this.tagDao = new TagDAOImpl();
	}

	@Override
	public List<GoodsVO> searchGoods(GoodsSearchVO searchVO) {
		int total = goodsDao.countGoods(searchVO);
		searchVO.computePagination(total);

		List<GoodsVO> list = goodsDao.findGoodsList(searchVO);
		populateSubTags(list);
		return list;
	}

	@Override
	public List<GoodsVO> getLatestGoodsForMain(List<Integer> blockedMainTagIds, int limit) {
		GoodsSearchVO searchVO = new GoodsSearchVO();
		searchVO.setPage(1);
		searchVO.setPageSize(limit);
		searchVO.setSort("latest");
		if (blockedMainTagIds != null) {
			searchVO.setBlockedMainTagIds(blockedMainTagIds);
		}
		List<GoodsVO> list = goodsDao.findGoodsList(searchVO);
		populateSubTags(list);
		return list;
	}

	@Override
	public List<GoodsVO> getPopularGoodsForMain(List<Integer> blockedMainTagIds, int limit) {
		GoodsSearchVO searchVO = new GoodsSearchVO();
		searchVO.setPage(1);
		searchVO.setPageSize(limit);
		searchVO.setSort("popular");
		if (blockedMainTagIds != null) {
			searchVO.setBlockedMainTagIds(blockedMainTagIds);
		}
		List<GoodsVO> list = goodsDao.findGoodsList(searchVO);
		populateSubTags(list);
		return list;
	}

	@Override
	public GoodsVO getGoodsDetail(int goodsId, boolean incrementView) {
		if (incrementView) {
			goodsDao.incrementViewCount(goodsId);
		}
		GoodsVO goods = goodsDao.findById(goodsId);
		if (goods != null) {
			List<SubTagVO> subTags = goodsDao.findSubTagsByGoodsId(goodsId);
			goods.setSubTags(subTags);
			List<Integer> subIds = new ArrayList<>();
			for (SubTagVO st : subTags) {
				subIds.add(st.getSubTagId());
			}
			goods.setSubTagIds(subIds);
		}
		return goods;
	}

	@Override
	public int registerGoods(GoodsVO goods, List<Integer> subTagIds) throws Exception {
		validateGoodsFields(goods);
		List<Integer> uniqueSubIds = deduplicateIds(subTagIds);

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			// 대표태그 및 서브태그 활성 여부 DB 검증 (GOODS-003)
			if (!tagDao.isActiveMainTag(conn, goods.getMainTagId())) {
				throw new IllegalArgumentException("선택하신 대표태그가 유효하지 않거나 비활성 상태입니다.");
			}
			if (!uniqueSubIds.isEmpty()) {
				int activeSubCnt = tagDao.countActiveSubTagsByIds(conn, uniqueSubIds);
				if (activeSubCnt != uniqueSubIds.size()) {
					throw new IllegalArgumentException("선택하신 서브태그 중 유효하지 않거나 비활성화된 태그가 있습니다.");
				}
			}

			int newGoodsId = goodsDao.nextGoodsId(conn);
			goods.setGoodsId(newGoodsId);
			goodsDao.insertGoods(conn, goods);

			for (Integer subId : uniqueSubIds) {
				goodsDao.insertGoodsSubTag(conn, newGoodsId, subId);
			}

			conn.commit();
			return newGoodsId;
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
	public void updateGoods(int sessionUserId, GoodsVO goods, List<Integer> subTagIds) throws Exception {
		GoodsVO existing = goodsDao.findById(goods.getGoodsId());
		if (existing == null) {
			throw new IllegalArgumentException("존재하지 않는 굿즈입니다.");
		}
		if (existing.getSellerId() != sessionUserId) {
			throw new SecurityException("본인이 등록한 굿즈만 수정할 수 있습니다.");
		}
		if ("BLIND".equals(existing.getStatus())) {
			throw new IllegalStateException("관리자에 의해 판매 중지(BLIND)된 굿즈는 수정할 수 없습니다.");
		}

		validateGoodsFields(goods);
		goods.setSellerId(sessionUserId);
		List<Integer> uniqueSubIds = deduplicateIds(subTagIds);

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			if (!tagDao.isActiveMainTag(conn, goods.getMainTagId())) {
				throw new IllegalArgumentException("선택하신 대표태그가 유효하지 않거나 비활성 상태입니다.");
			}
			if (!uniqueSubIds.isEmpty()) {
				int activeSubCnt = tagDao.countActiveSubTagsByIds(conn, uniqueSubIds);
				if (activeSubCnt != uniqueSubIds.size()) {
					throw new IllegalArgumentException("선택하신 서브태그 중 유효하지 않거나 비활성화된 태그가 있습니다.");
				}
			}

			goodsDao.updateGoods(conn, goods);
			goodsDao.deleteGoodsSubTags(conn, goods.getGoodsId());
			for (Integer subId : uniqueSubIds) {
				goodsDao.insertGoodsSubTag(conn, goods.getGoodsId(), subId);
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
	public DeleteResult deleteGoods(int sessionUserId, int goodsId) throws Exception {
		GoodsVO existing = goodsDao.findById(goodsId);
		if (existing == null) {
			throw new IllegalArgumentException("존재하지 않는 굿즈입니다.");
		}
		if (existing.getSellerId() != sessionUserId) {
			throw new SecurityException("본인이 등록한 굿즈만 삭제할 수 있습니다.");
		}

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			// 주문 이력 존재 시 판매 중단(STOPPED)으로 논리 삭제 처리 (GOODS-003)
			boolean hasOrders = goodsDao.hasOrderHistory(conn, goodsId);
			if (hasOrders) {
				goodsDao.stopGoods(conn, goodsId);
				conn.commit();
				return new DeleteResult(true, null);
			} else {
				goodsDao.deleteGoodsPhysically(conn, goodsId);
				conn.commit();
				return new DeleteResult(false, existing.getImagePath());
			}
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
	public List<GoodsVO> searchGoodsForAdmin(String keyword, String statusFilter) {
		List<GoodsVO> list = goodsDao.findAllGoodsForAdmin(keyword, statusFilter);
		populateSubTags(list);
		return list;
	}

	@Override
	public void changeGoodsStatusByAdmin(int goodsId, String newStatus) throws Exception {
		if (!"BLIND".equals(newStatus) && !"ON_SALE".equals(newStatus)) {
			throw new IllegalArgumentException("변경 가능한 상품 상태는 BLIND(강제 판매중지) 또는 ON_SALE(판매 복구)입니다.");
		}
		GoodsVO existing = goodsDao.findById(goodsId);
		if (existing == null) {
			throw new IllegalArgumentException("존재하지 않는 굿즈입니다.");
		}
		goodsDao.updateGoodsStatusByAdmin(goodsId, newStatus);
	}

	private void validateGoodsFields(GoodsVO goods) {
		if (goods == null) {
			throw new IllegalArgumentException("굿즈 입력 정보가 올바르지 않습니다.");
		}
		String name = (goods.getGoodsName() == null) ? "" : goods.getGoodsName().trim();
		String desc = (goods.getDescription() == null) ? "" : goods.getDescription().trim();

		if (goods.getMainTagId() <= 0) {
			throw new IllegalArgumentException("대표태그를 반드시 1개 선택해주세요.");
		}
		if (name.isEmpty() || name.length() > 100) {
			throw new IllegalArgumentException("상품명은 1~100자 이내로 입력해주세요.");
		}
		if (desc.isEmpty() || desc.length() > 2000) {
			throw new IllegalArgumentException("상세 설명은 1~2000자 이내로 입력해주세요.");
		}
		if (goods.getPrice() < 0) {
			throw new IllegalArgumentException("판매 가격은 0원 이상이어야 합니다.");
		}
		if (goods.getStock() < 0) {
			throw new IllegalArgumentException("재고 수량은 0개 이상이어야 합니다.");
		}
		goods.setGoodsName(name);
		goods.setDescription(desc);
	}

	private List<Integer> deduplicateIds(List<Integer> ids) {
		if (ids == null || ids.isEmpty()) {
			return new ArrayList<>();
		}
		LinkedHashSet<Integer> set = new LinkedHashSet<>();
		for (Integer id : ids) {
			if (id != null && id > 0) {
				set.add(id);
			}
		}
		return new ArrayList<>(set);
	}

	private void populateSubTags(List<GoodsVO> list) {
		if (list == null || list.isEmpty()) {
			return;
		}
		List<Integer> goodsIds = new ArrayList<>();
		for (GoodsVO vo : list) {
			goodsIds.add(vo.getGoodsId());
		}
		Map<Integer, List<SubTagVO>> subMap = goodsDao.findSubTagsByGoodsIds(goodsIds);
		for (GoodsVO vo : list) {
			List<SubTagVO> tags = subMap.getOrDefault(vo.getGoodsId(), new ArrayList<>());
			vo.setSubTags(tags);
		}
	}
}
