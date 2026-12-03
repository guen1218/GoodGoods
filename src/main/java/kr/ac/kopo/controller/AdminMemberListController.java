package kr.ac.kopo.controller;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class AdminMemberListController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String keyword = request.getParameter("keyword");
		String status = request.getParameter("status");

		MemberService memberService = new MemberServiceImpl();
		List<MemberVO> memberList = memberService.searchMembersForAdmin(keyword, status);

		request.setAttribute("memberList", memberList);
		request.setAttribute("keyword", keyword);
		request.setAttribute("status", status);
		request.setAttribute("adminTab", "members");

		return "/admin/members.jsp";
	}
}
