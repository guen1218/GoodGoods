package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.event.service.EventService;
import kr.ac.kopo.event.service.EventServiceImpl;
import kr.ac.kopo.event.vo.EventVO;

public class EventListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String status = request.getParameter("status");
		if (!"ACTIVE".equals(status) && !"ENDED".equals(status) && !"ALL".equals(status)) {
			status = "ACTIVE";
		}

		EventService eventService = new EventServiceImpl();
		String queryFilter = "ALL".equals(status) ? "" : status;
		List<EventVO> eventList = eventService.getEventList(queryFilter);

		request.setAttribute("statusFilter", status);
		request.setAttribute("eventList", eventList);
		return "/event/list.jsp";
	}
}
