package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;
import kr.ac.kopo.order.vo.OrderVO;

public class MyOrderListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		OrderService orderService = new OrderServiceImpl();
		List<OrderVO> orderList = orderService.getBuyerOrderList(sessionUser.getUserId());

		request.setAttribute("orderList", orderList);
		request.setAttribute("activeTab", "orders");
		return "/mypage/orders.jsp";
	}
}
