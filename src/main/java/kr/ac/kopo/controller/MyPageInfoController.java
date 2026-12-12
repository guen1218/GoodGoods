package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

public class MyPageInfoController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		MemberService memberService = new MemberServiceImpl();
		TagService tagService = new TagServiceImpl();

		MemberVO member = memberService.getMemberById(sessionUser.getUserId());
		List<Integer> blockedTagIds = BlockedTagUtil.getEffectiveBlockedTagIds(request);

		request.setAttribute("member", member);
		request.setAttribute("mainTagList", tagService.getActiveMainTags());
		request.setAttribute("blockedTagIds", blockedTagIds);
		request.setAttribute("activeTab", "info");
		return "/mypage/info.jsp";
	}
}
