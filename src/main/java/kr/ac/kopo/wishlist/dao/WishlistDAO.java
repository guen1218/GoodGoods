package kr.ac.kopo.wishlist.dao;

import java.util.List;

import kr.ac.kopo.goods.vo.GoodsVO;

public interface WishlistDAO {

	boolean exists(int userId, int goodsId);

	void insert(int userId, int goodsId) throws Exception;

	void delete(int userId, int goodsId) throws Exception;

	List<GoodsVO> findWishedGoodsByUser(int userId);
}
