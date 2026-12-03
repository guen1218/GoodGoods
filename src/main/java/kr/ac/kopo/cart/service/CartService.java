package kr.ac.kopo.cart.service;

import java.util.List;

import kr.ac.kopo.cart.vo.CartVO;

public interface CartService {

	void addToCart(int userId, int goodsId, int quantity) throws Exception;

	List<CartVO> getCartList(int userId);

	List<CartVO> getSelectedCartItems(int userId, List<Integer> cartIds);

	void updateCartQuantity(int userId, int cartId, int newQuantity) throws Exception;

	void removeCartItems(int userId, List<Integer> cartIds) throws Exception;
}
