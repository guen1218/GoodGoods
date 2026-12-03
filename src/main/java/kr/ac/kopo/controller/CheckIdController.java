package kr.ac.kopo.controller;

import java.util.regex.Pattern;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.member.service.MemberService;
import kr.ac.kopo.member.service.MemberServiceImpl;

public class CheckIdController implements Controller {

	private static final Pattern LOGIN_ID_PATTERN = Pattern.compile("^[a-z0-9]{4,20}$");

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String loginId = request.getParameter("loginId");
		response.setContentType("application/json; charset=UTF-8");

		if (loginId == null || !LOGIN_ID_PATTERN.matcher(loginId.trim()).matches()) {
			response.getWriter().write("{\"available\":false,\"message\":\"아이디는 영문 소문자와 숫자 조합 4~20자여야 합니다.\"}");
			return null;
		}

		MemberService memberService = new MemberServiceImpl();
		boolean available = memberService.isLoginIdAvailable(loginId.trim());
		if (available) {
			response.getWriter().write("{\"available\":true,\"message\":\"사용 가능한 아이디입니다.\"}");
		} else {
			response.getWriter().write("{\"available\":false,\"message\":\"이미 사용 중인 아이디입니다.\"}");
		}
		return null;
	}
}
