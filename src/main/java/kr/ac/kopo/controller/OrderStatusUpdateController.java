package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;

public class OrderStatusUpdateController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		try {
			int orderItemId = Integer.parseInt(request.getParameter("orderItemId"));
			String nextStatus = request.getParameter("nextStatus");

			OrderService orderService = new OrderServiceImpl();
			orderService.updateDeliveryStatus(sessionUser.getUserId(), orderItemId, nextStatus);

			request.setAttribute("msg", "주문 항목의 배송 상태가 변경되었습니다.");
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "잘못된 주문 항목 번호입니다.");
		} catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
			request.setAttribute("msg", e.getMessage());
		}

		request.setAttribute("url", "/mypage/sales.do");
		return "/common/alert.jsp";
	}
}
