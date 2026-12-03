package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cart.service.CartService;
import kr.ac.kopo.cart.service.CartServiceImpl;
import kr.ac.kopo.cart.vo.CartVO;
import kr.ac.kopo.member.vo.MemberVO;

public class CartListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		CartService cartService = new CartServiceImpl();
		List<CartVO> cartList = cartService.getCartList(sessionUser.getUserId());

		request.setAttribute("cartList", cartList);
		return "/cart/list.jsp";
	}
}
