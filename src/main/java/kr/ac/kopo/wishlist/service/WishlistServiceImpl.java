package kr.ac.kopo.wishlist.service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import kr.ac.kopo.goods.dao.GoodsDAO;
import kr.ac.kopo.goods.dao.GoodsDAOImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.vo.SubTagVO;
import kr.ac.kopo.wishlist.dao.WishlistDAO;
import kr.ac.kopo.wishlist.dao.WishlistDAOImpl;

public class WishlistServiceImpl implements WishlistService {

	private final WishlistDAO wishlistDao;
	private final GoodsDAO goodsDao;

	public WishlistServiceImpl() {
		this.wishlistDao = new WishlistDAOImpl();
		this.goodsDao = new GoodsDAOImpl();
	}

	@Override
	public boolean isWished(int userId, int goodsId) {
		return wishlistDao.exists(userId, goodsId);
	}

	@Override
	public boolean toggleWishlist(int userId, int goodsId) throws Exception {
		GoodsVO goods = goodsDao.findById(goodsId);
		if (goods == null || "BLIND".equals(goods.getStatus())) {
			throw new IllegalArgumentException("존재하지 않거나 판매 중지된 상품입니다.");
		}
		if (wishlistDao.exists(userId, goodsId)) {
			wishlistDao.delete(userId, goodsId);
			return false; // 해제됨
		} else {
			wishlistDao.insert(userId, goodsId);
			return true; // 추가됨
		}
	}

	@Override
	public List<GoodsVO> getUserWishlist(int userId) {
		List<GoodsVO> list = wishlistDao.findWishedGoodsByUser(userId);
		if (!list.isEmpty()) {
			List<Integer> ids = new ArrayList<>();
			for (GoodsVO vo : list) {
				ids.add(vo.getGoodsId());
			}
			Map<Integer, List<SubTagVO>> subMap = goodsDao.findSubTagsByGoodsIds(ids);
			for (GoodsVO vo : list) {
				vo.setSubTags(subMap.getOrDefault(vo.getGoodsId(), new ArrayList<>()));
			}
		}
		return list;
	}
}
