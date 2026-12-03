package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;
import kr.ac.kopo.order.vo.OrderItemVO;

public class MySalesListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		OrderService orderService = new OrderServiceImpl();
		List<OrderItemVO> salesList = orderService.getSellerOrderItems(sessionUser.getUserId());

		int validSalesCount = 0;
		long validSalesAmount = 0L;
		for (OrderItemVO item : salesList) {
			if (!"CANCELLED".equals(item.getItemStatus())) {
				validSalesCount++;
				validSalesAmount += item.getSubTotal();
			}
		}

		request.setAttribute("salesList", salesList);
		request.setAttribute("validSalesCount", validSalesCount);
		request.setAttribute("validSalesAmount", validSalesAmount);
		request.setAttribute("activeTab", "sales");
		return "/mypage/sales.jsp";
	}
}
