package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.event.service.EventService;
import kr.ac.kopo.event.service.EventServiceImpl;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;

public class AdminEventListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String status = request.getParameter("status");
		EventService eventService = new EventServiceImpl();
		TagService tagService = new TagServiceImpl();

		request.setAttribute("status", status);
		request.setAttribute("eventList", eventService.getEventList(status));
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("adminTab", "events");
		return "/admin/events.jsp";
	}
}
