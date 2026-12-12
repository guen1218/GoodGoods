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
			appliedIds = tagService.saveUserBlockedTags(userVO.getUserId(), selectedIds);
			session.setAttribute(BlockedTagUtil.SESSION_ATTR, appliedIds);
			msg = appliedIds.isEmpty()
					? "숨긴 장르가 모두 해제되어 전체 장르 굿즈를 볼 수 있습니다."
					: "숨길 장르 설정이 계정에 저장되었습니다. (" + appliedIds.size() + "개 장르 숨김)";
		} else {
			appliedIds = tagService.filterValidActiveMainTagIds(selectedIds);
			session.setAttribute(BlockedTagUtil.SESSION_ATTR, appliedIds);
			BlockedTagUtil.saveGuestBlockedTagCookie(request, response, appliedIds);
			msg = appliedIds.isEmpty()
					? "숨긴 장르가 모두 해제되어 전체 장르 굿즈를 볼 수 있습니다."
					: "선택하신 " + appliedIds.size() + "개 장르 숨김 설정이 적용되었습니다.";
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
