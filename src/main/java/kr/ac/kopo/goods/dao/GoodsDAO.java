package kr.ac.kopo.goods.dao;

import java.sql.Connection;
import java.util.List;
import java.util.Map;

import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.vo.SubTagVO;

public interface GoodsDAO {

	int countGoods(GoodsSearchVO searchVO);

	List<GoodsVO> findGoodsList(GoodsSearchVO searchVO);

	Map<Integer, List<SubTagVO>> findSubTagsByGoodsIds(List<Integer> goodsIds);

	void incrementViewCount(int goodsId);

	GoodsVO findById(int goodsId);

	List<SubTagVO> findSubTagsByGoodsId(int goodsId);

	int nextGoodsId(Connection conn) throws Exception;

	void insertGoods(Connection conn, GoodsVO goods) throws Exception;

	void insertGoodsSubTag(Connection conn, int goodsId, int subTagId) throws Exception;

	void updateGoods(Connection conn, GoodsVO goods) throws Exception;

	void deleteGoodsSubTags(Connection conn, int goodsId) throws Exception;

	boolean hasOrderHistory(Connection conn, int goodsId) throws Exception;

	void stopGoods(Connection conn, int goodsId) throws Exception;

	void deleteGoodsPhysically(Connection conn, int goodsId) throws Exception;

	// 관리자 전체 굿즈 조회 및 BLIND 처리용 (GOODS-004)
	List<GoodsVO> findAllGoodsForAdmin(String keyword, String statusFilter);

	void updateGoodsStatusByAdmin(int goodsId, String status) throws Exception;
}
