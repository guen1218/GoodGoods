package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;

public class AdminTagListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		TagService tagService = new TagServiceImpl();

		request.setAttribute("mainTagList", tagService.getAllMainTags());
		request.setAttribute("subTagList", tagService.getAllSubTags());
		request.setAttribute("adminTab", "tags");

		return "/admin/tags.jsp";
	}
}
