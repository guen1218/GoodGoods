package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.cart.service.CartService;
import kr.ac.kopo.cart.service.CartServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class CartDeleteController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		List<Integer> cartIds = new ArrayList<>();
		String[] rawIds = request.getParameterValues("cartIds");
		if (rawIds != null) {
			for (String raw : rawIds) {
				try {
					cartIds.add(Integer.parseInt(raw.trim()));
				} catch (NumberFormatException ignore) {
				}
			}
		}
		String singleId = request.getParameter("cartId");
		if (singleId != null && !singleId.isBlank()) {
			try {
				cartIds.add(Integer.parseInt(singleId.trim()));
			} catch (NumberFormatException ignore) {
			}
		}

		if (cartIds.isEmpty()) {
			request.setAttribute("msg", "삭제할 상품을 선택해주세요.");
			request.setAttribute("url", "/cart/list.do");
			return "/common/alert.jsp";
		}

		CartService cartService = new CartServiceImpl();
		cartService.removeCartItems(sessionUser.getUserId(), cartIds);

		return "redirect:/cart/list.do";
	}
}
