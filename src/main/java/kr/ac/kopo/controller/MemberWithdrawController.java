package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class MemberWithdrawController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");
		String withdrawPassword = request.getParameter("withdrawPassword");

		if ("ADMIN".equals(sessionUser.getRole())) {
			request.setAttribute("msg", "관리자 계정은 탈퇴할 수 없습니다.");
			request.setAttribute("url", "/mypage/info.do");
			return "/common/alert.jsp";
		}

		try {
			MemberService memberService = new MemberServiceImpl();
			memberService.withdrawMember(sessionUser.getUserId(), withdrawPassword);

			session.invalidate();
			request.setAttribute("msg", "회원 탈퇴가 완료되었습니다. 그동안 GoodGoods를 이용해주셔서 감사합니다.");
			request.setAttribute("url", "/main.do");
		} catch (IllegalArgumentException | IllegalStateException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "/mypage/info.do");
		}

		return "/common/alert.jsp";
	}
}
