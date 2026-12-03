package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsSearchVO;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

public class GoodsListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		GoodsSearchVO searchVO = new GoodsSearchVO();

		// 1. 차단 대표태그 세션/쿠키 목록 주입 (SQL 단계 제외)
		searchVO.setBlockedMainTagIds(BlockedTagUtil.getEffectiveBlockedTagIds(request));

		// 2. 대표태그 단일 필터
		String mainTagParam = request.getParameter("mainTagId");
		if (mainTagParam != null && !mainTagParam.isBlank()) {
			try {
				int mId = Integer.parseInt(mainTagParam.trim());
				if (mId > 0) {
					searchVO.setMainTagId(mId);
				}
			} catch (NumberFormatException ignore) {
			}
		}

		// 3. 서브태그 다중 체크박스 필터
		String[] subParams = request.getParameterValues("subTagIds");
		if (subParams != null) {
			List<Integer> subIds = new ArrayList<>();
			for (String sp : subParams) {
				try {
					int sId = Integer.parseInt(sp.trim());
					if (sId > 0 && !subIds.contains(sId)) {
						subIds.add(sId);
					}
				} catch (NumberFormatException ignore) {
				}
			}
			searchVO.setSubTagIds(subIds);
		}

		// 4. 키워드, 정렬, 페이지 번호
		String keyword = request.getParameter("keyword");
		if (keyword != null && !keyword.trim().isEmpty()) {
			searchVO.setKeyword(keyword.trim());
		}

		String sort = request.getParameter("sort");
		if ("price_asc".equals(sort) || "price_desc".equals(sort) || "latest".equals(sort)) {
			searchVO.setSort(sort);
		}

		String pageParam = request.getParameter("page");
		if (pageParam != null && !pageParam.isBlank()) {
			try {
				searchVO.setPage(Math.max(1, Integer.parseInt(pageParam.trim())));
			} catch (NumberFormatException ignore) {
			}
		}

		GoodsService goodsService = new GoodsServiceImpl();
		List<GoodsVO> goodsList = goodsService.searchGoods(searchVO);

		TagService tagService = new TagServiceImpl();
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("subTagList", tagService.getActiveSubTags());
		request.setAttribute("searchVO", searchVO);
		request.setAttribute("goodsList", goodsList);

		return "/goods/list.jsp";
	}
}
