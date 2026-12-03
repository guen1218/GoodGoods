package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class MemberUpdateController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		String currentPassword = request.getParameter("currentPassword");
		String newPassword = request.getParameter("newPassword");
		String newPasswordConfirm = request.getParameter("newPasswordConfirm");

		if (newPassword != null && !newPassword.isEmpty() && !newPassword.equals(newPasswordConfirm)) {
			request.setAttribute("msg", "새 비밀번호와 새 비밀번호 확인이 일치하지 않습니다.");
			request.setAttribute("url", "BACK");
			return "/common/alert.jsp";
		}

		MemberVO formVO = new MemberVO();
		formVO.setNickname(request.getParameter("nickname"));
		formVO.setEmail(request.getParameter("email"));
		formVO.setPhone(request.getParameter("phone"));
		formVO.setAddress(request.getParameter("address"));

		try {
			MemberService memberService = new MemberServiceImpl();
			MemberVO updated = memberService.updateMember(sessionUser.getUserId(), currentPassword, formVO, newPassword);

			// 세션 사용자 정보 즉시 동기화
			session.setAttribute("userVO", updated);

			request.setAttribute("msg", "회원 정보가 수정되었습니다.");
			request.setAttribute("url", "/mypage/info.do");
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
		}

		return "/common/alert.jsp";
	}
}
