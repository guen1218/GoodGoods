package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.review.service.ReviewServiceImpl;
import kr.ac.kopo.wishlist.service.WishlistService;
import kr.ac.kopo.wishlist.service.WishlistServiceImpl;

public class GoodsDetailController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		int goodsId;
		try {
			goodsId = Integer.parseInt(request.getParameter("goodsId"));
		} catch (Exception e) {
			request.setAttribute("msg", "잘못된 상품 접근입니다.");
			request.setAttribute("url", "/goods/list.do");
			return "/common/alert.jsp";
		}

		GoodsService goodsService = new GoodsServiceImpl();
		GoodsVO goods = goodsService.getGoodsDetail(goodsId, true);
		if (goods == null) {
			request.setAttribute("msg", "존재하지 않는 굿즈입니다.");
			request.setAttribute("url", "/goods/list.do");
			return "/common/alert.jsp";
		}

		HttpSession session = request.getSession(false);
		MemberVO userVO = (session != null) ? (MemberVO) session.getAttribute("userVO") : null;

		// 판매중지(STOPPED) 또는 관리자 숨김(BLIND) 상품은 본인 판매자 및 관리자만 열람 허용
		if (!"ON_SALE".equals(goods.getStatus())) {
			boolean isOwner = (userVO != null && userVO.getUserId() == goods.getSellerId());
			boolean isAdmin = (userVO != null && "ADMIN".equals(userVO.getRole()));
			if (!isOwner && !isAdmin) {
				request.setAttribute("msg", "현재 판매가 중단되었거나 접근할 수 없는 굿즈입니다.");
				request.setAttribute("url", "/goods/list.do");
				return "/common/alert.jsp";
			}
		}

		boolean isWished = false;
		if (userVO != null) {
			WishlistService wishlistService = new WishlistServiceImpl();
			isWished = wishlistService.isWished(userVO.getUserId(), goodsId);
		}

		ReviewService reviewService = new ReviewServiceImpl();
		request.setAttribute("reviewList", reviewService.getReviewsByGoodsId(goodsId));
		request.setAttribute("goods", goods);
		request.setAttribute("isWished", isWished);
		return "/goods/detail.jsp";
	}
}
