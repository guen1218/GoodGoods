package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;

public class AdminDashboardController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		OrderService orderService = new OrderServiceImpl();

		request.setAttribute("overallSummary", orderService.getOverallOrderSummary());
		request.setAttribute("dailyStats", orderService.getDailyOrderStats());
		request.setAttribute("tagStats", orderService.getMainTagOrderStats());
		request.setAttribute("adminTab", "dashboard");

		return "/admin/dashboard.jsp";
	}
}
