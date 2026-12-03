package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;

public class OrderCancelController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		String returnUrl = request.getParameter("returnUrl");
		if (returnUrl == null || !returnUrl.startsWith("/") || returnUrl.startsWith("//") || returnUrl.contains("\r") || returnUrl.contains("\n")) {
			returnUrl = "/mypage/orders.do";
		}

		try {
			int orderItemId = Integer.parseInt(request.getParameter("orderItemId"));

			OrderService orderService = new OrderServiceImpl();
			orderService.cancelOrderItem(sessionUser.getUserId(), orderItemId);

			request.setAttribute("msg", "주문이 취소되었으며 차감되었던 굿즈 재고가 즉시 복구되었습니다.");
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "잘못된 주문 항목 번호입니다.");
		} catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
			request.setAttribute("msg", e.getMessage());
		}

		request.setAttribute("url", returnUrl);
		return "/common/alert.jsp";
	}
}
