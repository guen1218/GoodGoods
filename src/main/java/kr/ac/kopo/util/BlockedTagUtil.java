package kr.ac.kopo.util;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * 회원/비회원 공통 비선호 대표태그 세션 및 쿠키 관리 유틸리티 (TAG-002, TAG-003)
 */
public class BlockedTagUtil {

	public static final String SESSION_ATTR = "blockedTagIds";
	public static final String COOKIE_NAME = "gg_blocked_tags";
	private static final int COOKIE_MAX_AGE = 60 * 60 * 24 * 7; // 7일

	@SuppressWarnings("unchecked")
	public static List<Integer> getEffectiveBlockedTagIds(HttpServletRequest request) {
		HttpSession session = request.getSession();
		Object attr = session.getAttribute(SESSION_ATTR);
		if (attr instanceof List<?>) {
			return (List<Integer>) attr;
		}

		// 비회원 최초 접근 시 쿠키에서 임시 차단 목록 복원
		List<Integer> restored = new ArrayList<>();
		if (session.getAttribute("userVO") == null && request.getCookies() != null) {
			for (Cookie c : request.getCookies()) {
				if (COOKIE_NAME.equals(c.getName()) && c.getValue() != null && !c.getValue().isBlank()) {
					String[] parts = c.getValue().split("_");
					for (String p : parts) {
						try {
							int id = Integer.parseInt(p.trim());
							if (id > 0 && !restored.contains(id)) {
								restored.add(id);
							}
						} catch (NumberFormatException ignore) {
						}
					}
					break;
				}
			}
		}

		session.setAttribute(SESSION_ATTR, restored);
		return restored;
	}

	public static void saveGuestBlockedTagCookie(HttpServletRequest request, HttpServletResponse response, List<Integer> tagIds) {
		String path = request.getContextPath();
		if (path == null || path.isEmpty()) {
			path = "/";
		}

		if (tagIds == null || tagIds.isEmpty()) {
			Cookie clearCookie = new Cookie(COOKIE_NAME, "");
			clearCookie.setMaxAge(0);
			clearCookie.setPath(path);
			clearCookie.setHttpOnly(true);
			response.addCookie(clearCookie);
			return;
		}

		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < tagIds.size(); i++) {
			if (i > 0) {
				sb.append("_");
			}
			sb.append(tagIds.get(i));
		}

		Cookie cookie = new Cookie(COOKIE_NAME, sb.toString());
		cookie.setMaxAge(COOKIE_MAX_AGE);
		cookie.setPath(path);
		cookie.setHttpOnly(true);
		response.addCookie(cookie);
	}
}
