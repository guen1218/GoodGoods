package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

public class BlockedTagSaveController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String[] rawIds = request.getParameterValues("mainTagIds");
		List<Integer> selectedIds = new ArrayList<>();
		if (rawIds != null) {
			for (String raw : rawIds) {
				try {
					selectedIds.add(Integer.parseInt(raw.trim()));
				} catch (NumberFormatException ignore) {
				}
			}
		}

		HttpSession session = request.getSession();
		MemberVO userVO = (MemberVO) session.getAttribute("userVO");
		TagService tagService = new TagServiceImpl();

		List<Integer> appliedIds;
		String msg;
		if (userVO != null) {
			// 로그인 회원: DB(USER_BLOCKED_TAGS) 영구 저장 및 현재 세션 즉시 반영 (TAG-002)
			appliedIds = tagService.saveUserBlockedTags(userVO.getUserId(), selectedIds);
			session.setAttribute(BlockedTagUtil.SESSION_ATTR, appliedIds);
			msg = "비선호 대표태그 설정이 회원 계정에 저장되었습니다. (" + appliedIds.size() + "개 차단)";
		} else {
			// 비회원: 세션 및 쿠키에 임시 저장하여 사이트 탐색 중 자동 제외 (TAG-003)
			appliedIds = tagService.filterValidActiveMainTagIds(selectedIds);
			session.setAttribute(BlockedTagUtil.SESSION_ATTR, appliedIds);
			BlockedTagUtil.saveGuestBlockedTagCookie(request, response, appliedIds);
			msg = "비회원 임시 대표태그 차단 필터가 적용되었습니다. (" + appliedIds.size() + "개 차단)";
		}

		String returnUrl = request.getParameter("returnUrl");
		if (returnUrl == null || !returnUrl.startsWith("/") || returnUrl.startsWith("//") || returnUrl.contains("\r") || returnUrl.contains("\n")) {
			returnUrl = "/tag/blockForm.do";
		}

		request.setAttribute("msg", msg);
		request.setAttribute("url", returnUrl);
		return "/common/alert.jsp";
	}
}
