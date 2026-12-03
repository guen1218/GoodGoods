package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.wishlist.service.WishlistService;
import kr.ac.kopo.wishlist.service.WishlistServiceImpl;

public class WishlistListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		WishlistService wishlistService = new WishlistServiceImpl();
		List<GoodsVO> wishlistGoods = wishlistService.getUserWishlist(sessionUser.getUserId());

		request.setAttribute("wishlistGoods", wishlistGoods);
		request.setAttribute("activeTab", "wishlist");
		return "/mypage/wishlist.jsp";
	}
}
