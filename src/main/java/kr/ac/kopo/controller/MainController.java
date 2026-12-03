package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

public class MainController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		TagService tagService = new TagServiceImpl();
		GoodsService goodsService = new GoodsServiceImpl();

		List<Integer> blockedIds = BlockedTagUtil.getEffectiveBlockedTagIds(request);
		List<GoodsVO> latestGoods = goodsService.getLatestGoodsForMain(blockedIds, 8);

		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("goodsList", latestGoods);
		return "/main/main.jsp";
	}
}
