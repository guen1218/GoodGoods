package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.event.service.EventService;
import kr.ac.kopo.event.service.EventServiceImpl;

public class AdminEventStatusController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		if (!"POST".equalsIgnoreCase(request.getMethod())) {
			return "redirect:/admin/events.do";
		}

		try {
			int eventId = Integer.parseInt(request.getParameter("eventId"));
			String newStatus = request.getParameter("newStatus");

			EventService eventService = new EventServiceImpl();
			eventService.changeEventStatus(eventId, newStatus);

			String msg = "ACTIVE".equals(newStatus) ? "이벤트가 진행중 상태로 전환되었습니다." : "이벤트가 종료 상태로 변경되었습니다.";
			request.setAttribute("msg", msg);
			request.setAttribute("url", "/admin/events.do");
			return "/common/alert.jsp";
		} catch (Exception e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/admin/events.do");
			return "/common/alert.jsp";
		}
	}
}
