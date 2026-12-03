package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.order.service.OrderService;
import kr.ac.kopo.order.service.OrderServiceImpl;
import kr.ac.kopo.order.vo.OrderVO;

public class OrderPlaceController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		String mode = request.getParameter("mode");
		OrderVO shippingInfo = new OrderVO();
		shippingInfo.setReceiverName(request.getParameter("receiverName"));
		shippingInfo.setReceiverPhone(request.getParameter("receiverPhone"));
		shippingInfo.setDeliveryAddress(request.getParameter("deliveryAddress"));
		shippingInfo.setDeliveryMemo(request.getParameter("deliveryMemo"));

		try {
			OrderService orderService = new OrderServiceImpl();
			int orderId;

			if ("direct".equals(mode)) {
				int goodsId = Integer.parseInt(request.getParameter("goodsId"));
				int quantity = Integer.parseInt(request.getParameter("quantity"));
				orderId = orderService.placeDirectOrder(sessionUser.getUserId(), goodsId, quantity, shippingInfo);

			} else if ("cart".equals(mode)) {
				String[] rawIds = request.getParameterValues("cartIds");
				List<Integer> cartIds = new ArrayList<>();
				if (rawIds != null) {
					for (String raw : rawIds) {
						cartIds.add(Integer.parseInt(raw.trim()));
					}
				}
				orderId = orderService.placeCartOrder(sessionUser.getUserId(), cartIds, shippingInfo);
			} else {
				throw new IllegalArgumentException("잘못된 주문 방식입니다.");
			}

			request.setAttribute("msg", "주문 및 결제가 완료되었습니다! (주문번호 #" + orderId + ")");
			request.setAttribute("url", "/mypage/orders.do");

		} catch (IllegalArgumentException | IllegalStateException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "cart".equals(mode) ? "/cart/list.do" : "/goods/list.do");
		}

		return "/common/alert.jsp";
	}
}
