package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cart.service.CartService;
import kr.ac.kopo.cart.service.CartServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class CartAddController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		try {
			int goodsId = Integer.parseInt(request.getParameter("goodsId"));
			int quantity = Integer.parseInt(request.getParameter("quantity"));

			CartService cartService = new CartServiceImpl();
			cartService.addToCart(sessionUser.getUserId(), goodsId, quantity);

			request.setAttribute("msg", "장바구니에 굿즈를 담았습니다.");
			request.setAttribute("url", "/cart/list.do");
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "수량 정보가 올바르지 않습니다.");
			request.setAttribute("url", "BACK");
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
		}

		return "/common/alert.jsp";
	}
}
