package kr.ac.kopo.framework;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.ac.kopo.controller.Controller;

@WebServlet("*.do")
@MultipartConfig(
	fileSizeThreshold = 1024 * 1024,
	maxFileSize = 1024 * 1024 * 10,
	maxRequestSize = 1024 * 1024 * 50
)
public class DispatcherServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private HandlerMapping mappings;

	@Override
	public void init(ServletConfig config) throws ServletException {
		mappings = new HandlerMapping();
	}

	@Override
	protected void service(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");

		String context = request.getContextPath();
		String uri = request.getRequestURI().substring(context.length());

		System.out.println("요청 URI : " + uri);

		try {
			Controller control = mappings.getController(uri);
			if (control == null) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND, "요청하신 경로를 찾을 수 없습니다: " + uri);
				return;
			}

			String callPage = control.handleRequest(request, response);

			// AJAX 직접 응답 처리 시 null 반환 지원
			if (callPage == null) {
				return;
			}

			if (callPage.startsWith("redirect:")) {
				callPage = callPage.substring("redirect:".length());
				response.sendRedirect(request.getContextPath() + callPage);
			} else {
				RequestDispatcher dispatcher = request.getRequestDispatcher(callPage);
				dispatcher.forward(request, response);
			}

		} catch (Exception e) {
			e.printStackTrace();
			throw new ServletException(e);
		}
	}
}
