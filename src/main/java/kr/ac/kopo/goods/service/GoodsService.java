package kr.ac.kopo.goods.service;

import java.util.List;

import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;

public interface GoodsService {

	class DeleteResult {
		private final boolean logicalStopped;
		private final String deletedImagePath;

		public DeleteResult(boolean logicalStopped, String deletedImagePath) {
			this.logicalStopped = logicalStopped;
			this.deletedImagePath = deletedImagePath;
		}

		public boolean isLogicalStopped() {
			return logicalStopped;
		}

		public String getDeletedImagePath() {
			return deletedImagePath;
		}
	}

	List<GoodsVO> searchGoods(GoodsSearchVO searchVO);

	List<GoodsVO> getLatestGoodsForMain(List<Integer> blockedMainTagIds, int limit);

	List<GoodsVO> getPopularGoodsForMain(List<Integer> blockedMainTagIds, int limit);

	GoodsVO getGoodsDetail(int goodsId, boolean incrementView);

	int registerGoods(GoodsVO goods, List<Integer> subTagIds) throws Exception;

	void updateGoods(int sessionUserId, GoodsVO goods, List<Integer> subTagIds) throws Exception;

	DeleteResult deleteGoods(int sessionUserId, int goodsId) throws Exception;

	// 관리자 전체 굿즈 조회 및 판매중지(BLIND) 관리 (GOODS-004)
	List<GoodsVO> searchGoodsForAdmin(String keyword, String statusFilter);

	void changeGoodsStatusByAdmin(int goodsId, String newStatus) throws Exception;
}
