package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;

public class AdminGoodsListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String keyword = request.getParameter("keyword");
		String status = request.getParameter("status");

		GoodsService goodsService = new GoodsServiceImpl();
		List<GoodsVO> goodsList = goodsService.searchGoodsForAdmin(keyword, status);

		request.setAttribute("goodsList", goodsList);
		request.setAttribute("keyword", keyword);
		request.setAttribute("status", status);
		request.setAttribute("adminTab", "goods");

		return "/admin/goods.jsp";
	}
}
