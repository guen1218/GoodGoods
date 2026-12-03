package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;

public class AdminTagSaveController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String target = request.getParameter("tagType"); // main | sub
		if (target == null || target.isBlank()) {
			target = request.getParameter("target");
		}
		String mode = request.getParameter("mode"); // add | update | delete
		if (mode == null || mode.isBlank()) {
			mode = request.getParameter("action");
		}

		try {
			TagService tagService = new TagServiceImpl();

			if ("add".equals(mode)) {
				String tagName = request.getParameter("tagName");
				String useYn = request.getParameter("useYn");
				tagService.addTagByAdmin(target, tagName, useYn);
				request.setAttribute("msg", "새 태그가 등록되었습니다.");

			} else if ("update".equals(mode)) {
				int tagId = Integer.parseInt(request.getParameter("tagId"));
				String tagName = request.getParameter("tagName");
				String useYn = request.getParameter("useYn");
				tagService.updateTagByAdmin(target, tagId, tagName, useYn);
				request.setAttribute("msg", "태그 정보가 수정되었습니다.");

			} else if ("delete".equals(mode)) {
				int tagId = Integer.parseInt(request.getParameter("tagId"));
				String resultMsg = tagService.deleteOrDeactivateTagByAdmin(target, tagId);
				request.setAttribute("msg", resultMsg);

			} else {
				throw new IllegalArgumentException("알 수 없는 요청 동작입니다.");
			}
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "태그 식별 번호가 올바르지 않습니다.");
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
		}

		request.setAttribute("url", "/admin/tags.do");
		return "/common/alert.jsp";
	}
}
