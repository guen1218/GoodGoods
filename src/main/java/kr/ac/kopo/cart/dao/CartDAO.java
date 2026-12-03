package kr.ac.kopo.cart.dao;

import java.sql.Connection;
import java.util.List;

import kr.ac.kopo.cart.vo.CartVO;

public interface CartDAO {

	CartVO findByUserAndGoods(int userId, int goodsId);

	CartVO findByCartIdAndUser(int cartId, int userId);

	List<CartVO> findCartListByUser(int userId);

	List<CartVO> findCartListByIdsAndUser(int userId, List<Integer> cartIds);

	void insertCart(int userId, int goodsId, int quantity) throws Exception;

	void updateQuantity(int cartId, int userId, int quantity) throws Exception;

	void deleteCartItems(int userId, List<Integer> cartIds) throws Exception;

	void deleteCartItemsTx(Connection conn, int userId, List<Integer> cartIds) throws Exception;
}
