package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.wishlist.service.WishlistService;
import kr.ac.kopo.wishlist.service.WishlistServiceImpl;

public class WishlistToggleController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		int goodsId;
		try {
			goodsId = Integer.parseInt(request.getParameter("goodsId"));
		} catch (Exception e) {
			return "redirect:/goods/list.do";
		}

		String returnUrl = request.getParameter("returnUrl");
		if (returnUrl == null || !returnUrl.startsWith("/") || returnUrl.startsWith("//") || returnUrl.contains("\r") || returnUrl.contains("\n")) {
			returnUrl = "/goods/detail.do?goodsId=" + goodsId;
		}

		try {
			WishlistService wishlistService = new WishlistServiceImpl();
			boolean added = wishlistService.toggleWishlist(sessionUser.getUserId(), goodsId);
			request.setAttribute("msg", added ? "찜 목록에 추가되었습니다." : "찜 목록에서 해제되었습니다.");
			request.setAttribute("url", returnUrl);
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/goods/list.do");
		}

		return "/common/alert.jsp";
	}
}
