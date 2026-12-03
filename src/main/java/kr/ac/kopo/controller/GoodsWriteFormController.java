package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;

public class GoodsWriteFormController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		TagService tagService = new TagServiceImpl();
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("subTagList", tagService.getActiveSubTags());
		return "/goods/writeForm.jsp";
	}
}
