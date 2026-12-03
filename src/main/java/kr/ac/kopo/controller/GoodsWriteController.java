package kr.ac.kopo.controller;

import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import kr.ac.kopo.goods.service.GoodsService;
import kr.ac.kopo.goods.service.GoodsServiceImpl;
import kr.ac.kopo.goods.vo.GoodsVO;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.util.FileUploadUtil;
import kr.ac.kopo.util.FileUploadUtil.UploadResult;

public class GoodsWriteController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		UploadResult upload = null;
		try {
			int mainTagId = Integer.parseInt(request.getParameter("mainTagId"));
			int price = Integer.parseInt(request.getParameter("price"));
			int stock = Integer.parseInt(request.getParameter("stock"));
			String goodsName = request.getParameter("goodsName");
			String description = request.getParameter("description");

			List<Integer> subTagIds = new ArrayList<>();
			String[] rawSubIds = request.getParameterValues("subTagIds");
			if (rawSubIds != null) {
				for (String raw : rawSubIds) {
					subTagIds.add(Integer.parseInt(raw.trim()));
				}
			}

			Part imagePart = request.getPart("goodsImage");
			upload = FileUploadUtil.saveImage(imagePart, request);

			GoodsVO goods = new GoodsVO();
			goods.setSellerId(sessionUser.getUserId());
			goods.setMainTagId(mainTagId);
			goods.setGoodsName(goodsName);
			goods.setDescription(description);
			goods.setPrice(price);
			goods.setStock(stock);
			if (upload != null) {
				goods.setImagePath(upload.getSavedPath());
				goods.setOrigImageName(upload.getOriginalFileName());
			}

			GoodsService goodsService = new GoodsServiceImpl();
			int newGoodsId = goodsService.registerGoods(goods, subTagIds);

			request.setAttribute("msg", "굿즈가 등록되었습니다.");
			request.setAttribute("url", "/goods/detail.do?goodsId=" + newGoodsId);
		} catch (NumberFormatException e) {
			if (upload != null) {
				FileUploadUtil.deleteFileIfExists(upload.getSavedPath(), request);
			}
			request.setAttribute("msg", "대표태그, 가격, 재고 수량을 올바른 숫자로 입력해주세요.");
			request.setAttribute("url", "BACK");
		} catch (IllegalArgumentException e) {
			if (upload != null) {
				FileUploadUtil.deleteFileIfExists(upload.getSavedPath(), request);
			}
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
		} catch (Exception e) {
			if (upload != null) {
				FileUploadUtil.deleteFileIfExists(upload.getSavedPath(), request);
			}
			throw e;
		}

		return "/common/alert.jsp";
	}
}
