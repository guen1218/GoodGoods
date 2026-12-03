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

public class LoginProcessController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String loginId = request.getParameter("loginId");
		String password = request.getParameter("password");

		try {
			MemberService memberService = new MemberServiceImpl();
			MemberVO userVO = memberService.login(loginId, password);

			// 세션에 회원 고유번호, 아이디, 권한 및 DB 저장 차단 대표태그 목록 적재 (USER-002)
			HttpSession session = request.getSession();
			session.setAttribute("userVO", userVO);
			session.setAttribute("loginUserId", userVO.getUserId());
			session.setAttribute("loginId", userVO.getLoginId());
			session.setAttribute("loginRole", userVO.getRole());

			TagService tagService = new TagServiceImpl();
			List<Integer> blockedTagIds = tagService.getUserBlockedTagIds(userVO.getUserId());
			session.setAttribute(BlockedTagUtil.SESSION_ATTR, blockedTagIds);

			return "redirect:/main.do";

		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/login.do");
			return "/common/alert.jsp";
		}
	}
}
