package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class MyPageInfoController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		MemberService memberService = new MemberServiceImpl();
		MemberVO member = memberService.getMemberById(sessionUser.getUserId());

		request.setAttribute("member", member);
		request.setAttribute("activeTab", "info");
		return "/mypage/info.jsp";
	}
}
