package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.event.service.EventService;
import kr.ac.kopo.event.service.EventServiceImpl;
import kr.ac.kopo.event.vo.EventVO;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.util.BlockedTagUtil;

public class EventDetailController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		int eventId = 0;
		try {
			eventId = Integer.parseInt(request.getParameter("eventId"));
		} catch (Exception e) {
			request.setAttribute("msg", "잘못된 이벤트 번호입니다.");
			request.setAttribute("url", "/event/list.do");
			return "/common/alert.jsp";
		}

		EventService eventService = new EventServiceImpl();
		EventVO event = eventService.getEventDetail(eventId, true);
		if (event == null) {
			request.setAttribute("msg", "찾으시는 이벤트가 존재하지 않습니다.");
			request.setAttribute("url", "/event/list.do");
			return "/common/alert.jsp";
		}

		// 이벤트 연관 추천 굿즈 조회 (사용자의 숨김 장르 설정 자동 반영)
		GoodsService goodsService = new GoodsServiceImpl();
		List<Integer> blockedIds = BlockedTagUtil.getEffectiveBlockedTagIds(request);

		GoodsSearchVO searchVO = new GoodsSearchVO();
		searchVO.setPage(1);
		searchVO.setPageSize(4);
		searchVO.setSort("popular");
		searchVO.setBlockedMainTagIds(blockedIds);
		if (event.getMainTagId() != null && event.getMainTagId() > 0) {
			searchVO.setMainTagId(event.getMainTagId());
		}

		List<GoodsVO> relatedGoods = goodsService.searchGoods(searchVO);
		// 특정 장르 지정 이벤트인데 차단/재고 등으로 0건일 경우 전체 인기 추천 굿즈로 대체 표시
		if (relatedGoods.isEmpty() && event.getMainTagId() != null) {
			relatedGoods = goodsService.getPopularGoodsForMain(blockedIds, 4);
		}

		request.setAttribute("event", event);
		request.setAttribute("relatedGoods", relatedGoods);
		return "/event/detail.jsp";
	}
}
