package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.review.service.ReviewServiceImpl;

public class ReviewWriteController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		try {
			int orderItemId = Integer.parseInt(request.getParameter("orderItemId"));
			int rating = Integer.parseInt(request.getParameter("rating"));
			String content = request.getParameter("content");

			ReviewService reviewService = new ReviewServiceImpl();
			int goodsId = reviewService.writeReview(sessionUser.getUserId(), orderItemId, rating, content);

			request.setAttribute("msg", "구매 확정 리뷰가 등록되었습니다.");
			request.setAttribute("url", "/goods/detail.do?goodsId=" + goodsId);
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "별점 또는 주문 항목 정보가 올바르지 않습니다.");
			request.setAttribute("url", "/mypage/orders.do");
		} catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/mypage/orders.do");
		}

		return "/common/alert.jsp";
	}
}
