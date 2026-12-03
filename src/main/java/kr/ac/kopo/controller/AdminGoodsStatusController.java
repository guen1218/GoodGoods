package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;

public class AdminGoodsStatusController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		try {
			int goodsId = Integer.parseInt(request.getParameter("goodsId"));
			String newStatus = request.getParameter("newStatus");

			GoodsService goodsService = new GoodsServiceImpl();
			goodsService.changeGoodsStatusByAdmin(goodsId, newStatus);

			request.setAttribute("msg", "BLIND".equals(newStatus)
					? "해당 굿즈가 강제 판매 중지(BLIND) 처리되어 일반 목록 및 검색에서 즉시 제외되었습니다."
					: "해당 굿즈가 정상 판매(ON_SALE) 상태로 복구되었습니다.");
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "잘못된 상품 번호입니다.");
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
		}

		request.setAttribute("url", "/admin/goods.do");
		return "/common/alert.jsp";
	}
}
