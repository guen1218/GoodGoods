package kr.ac.kopo.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;
import kr.ac.kopo.member.vo.MemberVO;

public class JoinProcessController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String loginId = request.getParameter("loginId");
		String password = request.getParameter("password");
		String passwordConfirm = request.getParameter("passwordConfirm");
		String nickname = request.getParameter("nickname");
		String email = request.getParameter("email");
		String phone = request.getParameter("phone");
		String address = request.getParameter("address");

		if (password == null || !password.equals(passwordConfirm)) {
			request.setAttribute("msg", "비밀번호와 비밀번호 확인이 일치하지 않습니다.");
			request.setAttribute("url", "BACK");
			return "/common/alert.jsp";
		}

		MemberVO member = new MemberVO();
		member.setLoginId(loginId);
		member.setNickname(nickname);
		member.setEmail(email);
		member.setPhone(phone);
		member.setAddress(address);

		try {
			MemberService memberService = new MemberServiceImpl();
			memberService.registerMember(member, password);

			request.setAttribute("msg", "회원가입이 완료되었습니다. 로그인 후 서비스를 이용해주세요.");
			request.setAttribute("url", "/login.do");
		} catch (IllegalArgumentException e) {
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
		}

		return "/common/alert.jsp";
	}
}
