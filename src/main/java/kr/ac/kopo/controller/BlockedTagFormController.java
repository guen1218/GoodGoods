package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

public class BlockedTagFormController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		TagService tagService = new TagServiceImpl();
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("blockedTagIds", BlockedTagUtil.getEffectiveBlockedTagIds(request));
		request.setAttribute("activeTab", "blocked");
		return "/tag/blockForm.jsp";
	}
}
