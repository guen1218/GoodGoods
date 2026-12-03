package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cart.service.CartService;
import kr.ac.kopo.cart.service.CartServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class CartUpdateController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		try {
			int cartId = Integer.parseInt(request.getParameter("cartId"));
			int quantity = Integer.parseInt(request.getParameter("quantity"));

			CartService cartService = new CartServiceImpl();
			cartService.updateCartQuantity(sessionUser.getUserId(), cartId, quantity);

			return "redirect:/cart/list.do";
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "수량을 올바른 숫자로 입력해주세요.");
			request.setAttribute("url", "/cart/list.do");
			return "/common/alert.jsp";
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/cart/list.do");
			return "/common/alert.jsp";
		}
	}
}
