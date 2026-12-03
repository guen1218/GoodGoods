package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;

public class GoodsEditFormController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		int goodsId;
		try {
			goodsId = Integer.parseInt(request.getParameter("goodsId"));
		} catch (Exception e) {
			request.setAttribute("msg", "잘못된 상품 접근입니다.");
			request.setAttribute("url", "/goods/list.do");
			return "/common/alert.jsp";
		}

		GoodsService goodsService = new GoodsServiceImpl();
		GoodsVO goods = goodsService.getGoodsDetail(goodsId, false);

		// 컨트롤러 레벨 판매자 본인 1차 검증 (SEC-001)
		if (goods == null || goods.getSellerId() != sessionUser.getUserId()) {
			request.setAttribute("msg", "본인이 등록한 굿즈만 수정할 수 있습니다.");
			request.setAttribute("url", "/goods/list.do");
			return "/common/alert.jsp";
		}
		if ("BLIND".equals(goods.getStatus())) {
			request.setAttribute("msg", "관리자에 의해 판매 중지(BLIND)된 굿즈는 수정할 수 없습니다.");
			request.setAttribute("url", "/goods/detail.do?goodsId=" + goodsId);
			return "/common/alert.jsp";
		}

		TagService tagService = new TagServiceImpl();
		request.setAttribute("goods", goods);
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("subTagList", tagService.getActiveSubTags());

		return "/goods/editForm.jsp";
	}
}
