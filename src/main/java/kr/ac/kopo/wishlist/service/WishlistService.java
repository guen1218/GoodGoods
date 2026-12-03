package kr.ac.kopo.wishlist.service;

import java.util.List;

import kr.ac.kopo.goods.vo.GoodsVO;

public interface WishlistService {

	boolean isWished(int userId, int goodsId);

	boolean toggleWishlist(int userId, int goodsId) throws Exception;

	List<GoodsVO> getUserWishlist(int userId);
}
