package kr.ac.kopo.filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.tag.service.TagService;
import kr.ac.kopo.tag.service.TagServiceImpl;
import kr.ac.kopo.util.BlockedTagUtil;

/**
 * URL 패턴별 로그인/관리자 권한 검증 및 상단 공통 차단태그 필터 데이터 적재 (SEC-001, TAG-002, TAG-003)
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

	private final TagService tagService = new TagServiceImpl();

	@Override
	public void doFilter(ServletRequest servletRequest, ServletResponse servletResponse, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest request = (HttpServletRequest) servletRequest;
		HttpServletResponse response = (HttpServletResponse) servletResponse;

		request.setCharacterEncoding("UTF-8");

		String contextPath = request.getContextPath();
		String uri = request.getRequestURI().substring(contextPath.length());

		// 정적 리소스 및 업로드 이미지는 즉시 통과
		if (uri.startsWith("/resources/") || uri.startsWith("/upload/")) {
			chain.doFilter(request, response);
			return;
		}

		// 비회원 쿠키 복원을 포함한 현재 세션의 차단 대표태그 목록 동기화
		BlockedTagUtil.getEffectiveBlockedTagIds(request);

		HttpSession session = request.getSession(false);
		MemberVO userVO = (session != null) ? (MemberVO) session.getAttribute("userVO") : null;

		// 1. 관리자 전용 경로 (/admin/*)
		if (uri.startsWith("/admin/")) {
			if (userVO == null) {
				denyOrRedirectLogin(request, response, "관리자 로그인이 필요한 페이지입니다.", "/login.do");
				return;
			}
			if (!"ADMIN".equals(userVO.getRole())) {
				denyOrRedirectLogin(request, response, "관리자만 접근할 수 있는 페이지입니다.", "/main.do");
				return;
			}
		}

		// 2. 로그인 사용자 전용 경로 (/mypage/*, /goods/write*, /goods/edit*, /goods/delete*, /cart/*, /order/*, /review/*, /wishlist/*)
		if (requiresLogin(uri) && userVO == null) {
			denyOrRedirectLogin(request, response, "로그인이 필요한 서비스입니다.", "/login.do");
			return;
		}

		// 상단 빠른 비선호 대표태그 필터용 활성 대표태그 목록 바인딩 (AJAX 요청 제외)
		if (!"XMLHttpRequest".equalsIgnoreCase(request.getHeader("X-Requested-With"))) {
			request.setAttribute("headerMainTags", tagService.getActiveMainTags());
		}

		chain.doFilter(request, response);
	}

	private boolean requiresLogin(String uri) {
		return uri.startsWith("/mypage/")
				|| uri.startsWith("/cart/")
				|| uri.startsWith("/order/")
				|| uri.startsWith("/review/")
				|| uri.startsWith("/wishlist/")
				|| uri.startsWith("/goods/write")
				|| uri.startsWith("/goods/edit")
				|| uri.startsWith("/goods/delete");
	}

	private void denyOrRedirectLogin(HttpServletRequest request, HttpServletResponse response, String msg, String url)
			throws IOException, ServletException {
		String requestedWith = request.getHeader("X-Requested-With");
		if ("XMLHttpRequest".equalsIgnoreCase(requestedWith)) {
			response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
			response.setContentType("application/json; charset=UTF-8");
			response.getWriter().write("{\"success\":false,\"message\":\"" + msg + "\"}");
			return;
		}
		request.setAttribute("msg", msg);
		request.setAttribute("url", url);
		request.getRequestDispatcher("/common/alert.jsp").forward(request, response);
	}
}
