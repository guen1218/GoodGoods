package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import kr.ac.kopo.event.service.EventService;
import kr.ac.kopo.event.service.EventServiceImpl;
import kr.ac.kopo.event.vo.EventVO;
import kr.ac.kopo.util.FileUploadUtil;
import kr.ac.kopo.util.FileUploadUtil.UploadResult;

public class AdminEventWriteController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		if (!"POST".equalsIgnoreCase(request.getMethod())) {
			return "redirect:/admin/events.do";
		}

		UploadResult uploadResult = null;
		try {
			Part bannerPart = request.getPart("bannerImage");
			if (bannerPart != null && bannerPart.getSize() > 0) {
				uploadResult = FileUploadUtil.saveImage(bannerPart, request);
			}

			EventVO vo = new EventVO();
			vo.setTitle(request.getParameter("title"));
			vo.setSubtitle(request.getParameter("subtitle"));
			vo.setBadgeText(request.getParameter("badgeText"));
			vo.setPeriodText(request.getParameter("periodText"));
			vo.setContent(request.getParameter("content"));
			vo.setStatus(request.getParameter("status"));

			String mainTagParam = request.getParameter("mainTagId");
			if (mainTagParam != null && !mainTagParam.trim().isEmpty()) {
				vo.setMainTagId(Integer.parseInt(mainTagParam.trim()));
			}
			if (uploadResult != null) {
				vo.setBannerImage(uploadResult.getSavedPath());
			}

			EventService eventService = new EventServiceImpl();
			eventService.registerEvent(vo);

			request.setAttribute("msg", "새 이벤트가 정상 등록되었습니다.");
			request.setAttribute("url", "/admin/events.do");
			return "/common/alert.jsp";
		} catch (Exception e) {
			if (uploadResult != null) {
				FileUploadUtil.deleteFileIfExists(uploadResult.getSavedPath(), request);
			}
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/admin/events.do");
			return "/common/alert.jsp";
		}
	}
}
