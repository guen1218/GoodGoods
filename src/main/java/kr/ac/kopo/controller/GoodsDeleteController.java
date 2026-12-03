package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsService.DeleteResult;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.util.FileUploadUtil;

public class GoodsDeleteController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		try {
			int goodsId = Integer.parseInt(request.getParameter("goodsId"));

			GoodsService goodsService = new GoodsServiceImpl();
			DeleteResult result = goodsService.deleteGoods(sessionUser.getUserId(), goodsId);

			if (result.isLogicalStopped()) {
				request.setAttribute("msg", "주문 이력이 존재하는 굿즈이므로 거래 보존을 위해 판매 중단(STOPPED) 처리되었습니다.");
			} else {
				if (result.getDeletedImagePath() != null) {
					FileUploadUtil.deleteFileIfExists(result.getDeletedImagePath(), request);
				}
				request.setAttribute("msg", "굿즈가 삭제되었습니다.");
			}
			request.setAttribute("url", "/goods/list.do");

		} catch (IllegalArgumentException | SecurityException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/goods/list.do");
		}

		return "/common/alert.jsp";
	}
}
