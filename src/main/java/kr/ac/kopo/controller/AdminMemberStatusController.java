package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;

public class AdminMemberStatusController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		try {
			int userId = Integer.parseInt(request.getParameter("userId"));
			String newStatus = request.getParameter("newStatus");

			MemberService memberService = new MemberServiceImpl();
			memberService.changeMemberStatusByAdmin(userId, newStatus);

			request.setAttribute("msg", "SUSPENDED".equals(newStatus)
					? "해당 회원의 계정이 정지(SUSPENDED) 처리되었습니다."
					: "해당 회원의 계정이 정상(ACTIVE) 상태로 변경되었습니다.");
		} catch (NumberFormatException e) {
			request.setAttribute("msg", "잘못된 회원 번호입니다.");
		} catch (IllegalArgumentException | IllegalStateException e) {
			request.setAttribute("msg", e.getMessage());
		}

		request.setAttribute("url", "/admin/members.do");
		return "/common/alert.jsp";
	}
}
