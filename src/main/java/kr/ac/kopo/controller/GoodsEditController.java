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

public class GoodsEditController implements Controller {

	@Override
	public String handleRequest(HttpServletRequest request, HttpServletResponse response) throws Exception {
		HttpSession session = request.getSession();
		MemberVO sessionUser = (MemberVO) session.getAttribute("userVO");

		UploadResult newUpload = null;
		try {
			int goodsId = Integer.parseInt(request.getParameter("goodsId"));
			int mainTagId = Integer.parseInt(request.getParameter("mainTagId"));
			int price = Integer.parseInt(request.getParameter("price"));
			int stock = Integer.parseInt(request.getParameter("stock"));
			String goodsName = request.getParameter("goodsName");
			String description = request.getParameter("description");
			String removeImage = request.getParameter("removeImage");

			GoodsService goodsService = new GoodsServiceImpl();
			GoodsVO existing = goodsService.getGoodsDetail(goodsId, false);

			// 컨트롤러 레벨 판매자 본인 1차 검증 (Service에서 2차 이중 검증 수행)
			if (existing == null || existing.getSellerId() != sessionUser.getUserId()) {
				request.setAttribute("msg", "본인이 등록한 굿즈만 수정할 수 있습니다.");
				request.setAttribute("url", "/goods/list.do");
				return "/common/alert.jsp";
			}

			List<Integer> subTagIds = new ArrayList<>();
			String[] rawSubIds = request.getParameterValues("subTagIds");
			if (rawSubIds != null) {
				for (String raw : rawSubIds) {
					subTagIds.add(Integer.parseInt(raw.trim()));
				}
			}

			Part imagePart = request.getPart("goodsImage");
			newUpload = FileUploadUtil.saveImage(imagePart, request);

			GoodsVO updateVO = new GoodsVO();
			updateVO.setGoodsId(goodsId);
			updateVO.setMainTagId(mainTagId);
			updateVO.setGoodsName(goodsName);
			updateVO.setDescription(description);
			updateVO.setPrice(price);
			updateVO.setStock(stock);

			String oldImageToDelete = null;
			if (newUpload != null) {
				updateVO.setImagePath(newUpload.getSavedPath());
				updateVO.setOrigImageName(newUpload.getOriginalFileName());
				oldImageToDelete = existing.getImagePath();
			} else if ("Y".equals(removeImage)) {
				updateVO.setImagePath(null);
				updateVO.setOrigImageName(null);
				oldImageToDelete = existing.getImagePath();
			} else {
				updateVO.setImagePath(existing.getImagePath());
				updateVO.setOrigImageName(existing.getOrigImageName());
			}

			goodsService.updateGoods(sessionUser.getUserId(), updateVO, subTagIds);

			if (oldImageToDelete != null) {
				FileUploadUtil.deleteFileIfExists(oldImageToDelete, request);
			}

			request.setAttribute("msg", "굿즈 정보가 수정되었습니다.");
			request.setAttribute("url", "/goods/detail.do?goodsId=" + goodsId);

		} catch (NumberFormatException e) {
			if (newUpload != null) {
				FileUploadUtil.deleteFileIfExists(newUpload.getSavedPath(), request);
			}
			request.setAttribute("msg", "대표태그, 가격, 재고 수량을 올바른 숫자로 입력해주세요.");
			request.setAttribute("url", "BACK");
		} catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
			if (newUpload != null) {
				FileUploadUtil.deleteFileIfExists(newUpload.getSavedPath(), request);
			}
			request.setAttribute("msg", e.getMessage());
			request.setAttribute("url", "BACK");
		} catch (Exception e) {
			if (newUpload != null) {
				FileUploadUtil.deleteFileIfExists(newUpload.getSavedPath(), request);
			}
			throw e;
		}

		return "/common/alert.jsp";
	}
}
