package kr.ac.kopo.cart.service;

import java.util.List;

import kr.ac.kopo.cart.dao.CartDAO;
import kr.ac.kopo.cart.dao.CartDAOImpl;
import kr.ac.kopo.cart.vo.CartVO;
import kr.ac.kopo.goods.dao.GoodsDAO;
import kr.ac.kopo.goods.dao.GoodsDAOImpl;
import kr.ac.kopo.goods.vo.GoodsVO;

public class CartServiceImpl implements CartService {

	private final CartDAO cartDao;
	private final GoodsDAO goodsDao;

	public CartServiceImpl() {
		this.cartDao = new CartDAOImpl();
		this.goodsDao = new GoodsDAOImpl();
	}

	@Override
	public void addToCart(int userId, int goodsId, int quantity) throws Exception {
		if (quantity < 1) {
			throw new IllegalArgumentException("담을 수량은 1개 이상이어야 합니다.");
		}

		GoodsVO goods = goodsDao.findById(goodsId);
		if (goods == null || !"ON_SALE".equals(goods.getStatus())) {
			throw new IllegalArgumentException("현재 판매 중인 굿즈만 장바구니에 담을 수 있습니다.");
		}

		// 본인 등록 굿즈 장바구니 담기 차단 (CART-001)
		if (goods.getSellerId() == userId) {
			throw new IllegalArgumentException("본인이 등록한 굿즈는 장바구니에 담을 수 없습니다.");
		}

		if (goods.getStock() <= 0) {
			throw new IllegalArgumentException("품절된 굿즈입니다.");
		}

		CartVO existing = cartDao.findByUserAndGoods(userId, goodsId);
		if (existing != null) {
			// 동일 상품 존재 시 수량 합산 및 잔여 재고 초과 방지 (CART-001)
			int mergedQty = existing.getQuantity() + quantity;
			if (mergedQty > goods.getStock()) {
				throw new IllegalArgumentException(
						"장바구니 기존 수량(" + existing.getQuantity() + "개)을 합산하면 잔여 재고(" + goods.getStock() + "개)를 초과합니다.");
			}
			cartDao.updateQuantity(existing.getCartId(), userId, mergedQty);
		} else {
			if (quantity > goods.getStock()) {
				throw new IllegalArgumentException("선택 수량이 잔여 재고(" + goods.getStock() + "개)를 초과합니다.");
			}
			cartDao.insertCart(userId, goodsId, quantity);
		}
	}

	@Override
	public List<CartVO> getCartList(int userId) {
		return cartDao.findCartListByUser(userId);
	}

	@Override
	public List<CartVO> getSelectedCartItems(int userId, List<Integer> cartIds) {
		return cartDao.findCartListByIdsAndUser(userId, cartIds);
	}

	@Override
	public void updateCartQuantity(int userId, int cartId, int newQuantity) throws Exception {
		if (newQuantity < 1) {
			throw new IllegalArgumentException("수량은 1개 이상이어야 합니다.");
		}

		CartVO cartItem = cartDao.findByCartIdAndUser(cartId, userId);
		if (cartItem == null) {
			throw new IllegalArgumentException("존재하지 않는 장바구니 항목입니다.");
		}
		if (!"ON_SALE".equals(cartItem.getGoodsStatus())) {
			throw new IllegalArgumentException("현재 판매 중이 아닌 상품은 수량을 변경할 수 없습니다.");
		}
		if (newQuantity > cartItem.getStock()) {
			throw new IllegalArgumentException("잔여 재고(" + cartItem.getStock() + "개)를 초과하여 수량을 설정할 수 없습니다.");
		}

		cartDao.updateQuantity(cartId, userId, newQuantity);
	}

	@Override
	public void removeCartItems(int userId, List<Integer> cartIds) throws Exception {
		if (cartIds == null || cartIds.isEmpty()) {
			throw new IllegalArgumentException("삭제할 장바구니 상품을 선택해주세요.");
		}
		cartDao.deleteCartItems(userId, cartIds);
	}
}
