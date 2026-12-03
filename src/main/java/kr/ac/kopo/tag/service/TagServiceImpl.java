package kr.ac.kopo.tag.service;

import java.sql.Connection;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import kr.ac.kopo.tag.dao.TagDAO;
import kr.ac.kopo.tag.dao.TagDAOImpl;
import kr.ac.kopo.tag.vo.MainTagVO;
import kr.ac.kopo.tag.vo.SubTagVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class TagServiceImpl implements TagService {

	private final TagDAO tagDao;

	public TagServiceImpl() {
		this.tagDao = new TagDAOImpl();
	}

	@Override
	public List<MainTagVO> getActiveMainTags() {
		return tagDao.findActiveMainTags();
	}

	@Override
	public List<SubTagVO> getActiveSubTags() {
		return tagDao.findActiveSubTags();
	}

	@Override
	public List<MainTagVO> getAllMainTags() {
		return tagDao.findAllMainTags();
	}

	@Override
	public List<SubTagVO> getAllSubTags() {
		return tagDao.findAllSubTags();
	}

	@Override
	public List<Integer> getUserBlockedTagIds(int userId) {
		return tagDao.findBlockedMainTagIdsByUser(userId);
	}

	@Override
	public List<Integer> filterValidActiveMainTagIds(List<Integer> candidateIds) {
		List<Integer> valid = new ArrayList<>();
		if (candidateIds == null || candidateIds.isEmpty()) {
			return valid;
		}
		Set<Integer> activeSet = new LinkedHashSet<>();
		for (MainTagVO tag : tagDao.findActiveMainTags()) {
			activeSet.add(tag.getMainTagId());
		}
		for (Integer id : candidateIds) {
			if (id != null && activeSet.contains(id) && !valid.contains(id)) {
				valid.add(id);
			}
		}
		return valid;
	}

	@Override
	public List<Integer> saveUserBlockedTags(int userId, List<Integer> mainTagIds) throws Exception {
		List<Integer> validIds = filterValidActiveMainTagIds(mainTagIds);

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			tagDao.deleteAllBlockedTagsByUser(conn, userId);
			for (Integer tagId : validIds) {
				tagDao.insertBlockedTag(conn, userId, tagId);
			}

			conn.commit();
			return validIds;
		} catch (Exception e) {
			if (conn != null) {
				try {
					conn.rollback();
				} catch (Exception ex) {
					ex.printStackTrace();
				}
			}
			throw e;
		} finally {
			JDBCClose.close(conn);
		}
	}

	@Override
	public void addTagByAdmin(String targetType, String tagName, String useYn) throws Exception {
		String cleanName = validateTagName(tagName);
		String normalizedUse = "N".equalsIgnoreCase(useYn) ? "N" : "Y";

		if ("main".equalsIgnoreCase(targetType)) {
			if (tagDao.existsMainTagName(cleanName, -1)) {
				throw new IllegalArgumentException("이미 동일한 이름의 대표태그가 존재합니다.");
			}
			tagDao.insertMainTag(cleanName, normalizedUse);
		} else if ("sub".equalsIgnoreCase(targetType)) {
			if (tagDao.existsSubTagName(cleanName, -1)) {
				throw new IllegalArgumentException("이미 동일한 이름의 서브태그가 존재합니다.");
			}
			tagDao.insertSubTag(cleanName, normalizedUse);
		} else {
			throw new IllegalArgumentException("올바르지 않은 태그 구분입니다.");
		}
	}

	@Override
	public void updateTagByAdmin(String targetType, int tagId, String tagName, String useYn) throws Exception {
		String cleanName = validateTagName(tagName);
		String normalizedUse = "N".equalsIgnoreCase(useYn) ? "N" : "Y";

		if ("main".equalsIgnoreCase(targetType)) {
			if (tagDao.existsMainTagName(cleanName, tagId)) {
				throw new IllegalArgumentException("이미 동일한 이름의 대표태그가 존재합니다.");
			}
			tagDao.updateMainTag(tagId, cleanName, normalizedUse);
		} else if ("sub".equalsIgnoreCase(targetType)) {
			if (tagDao.existsSubTagName(cleanName, tagId)) {
				throw new IllegalArgumentException("이미 동일한 이름의 서브태그가 존재합니다.");
			}
			tagDao.updateSubTag(tagId, cleanName, normalizedUse);
		} else {
			throw new IllegalArgumentException("올바르지 않은 태그 구분입니다.");
		}
	}

	@Override
	public String deleteOrDeactivateTagByAdmin(String targetType, int tagId) throws Exception {
		// 이미 굿즈에 매핑되어 사용 중인 태그는 물리 삭제를 제한하고 USE_YN = 'N' 비활성화 처리 (TAG-001)
		if ("main".equalsIgnoreCase(targetType)) {
			int mappedCnt = tagDao.countGoodsByMainTag(tagId);
			if (mappedCnt > 0) {
				tagDao.deactivateMainTag(tagId);
				return "이미 " + mappedCnt + "개의 굿즈에 매핑된 대표태그이므로 물리 삭제를 제한하고 비활성(N) 처리했습니다.";
			}
			tagDao.deleteMainTagPhysically(tagId);
			return "사용 이력이 없는 대표태그가 삭제되었습니다.";
		} else if ("sub".equalsIgnoreCase(targetType)) {
			int mappedCnt = tagDao.countGoodsBySubTag(tagId);
			if (mappedCnt > 0) {
				tagDao.deactivateSubTag(tagId);
				return "이미 " + mappedCnt + "개의 굿즈에 매핑된 서브태그이므로 물리 삭제를 제한하고 비활성(N) 처리했습니다.";
			}
			tagDao.deleteSubTagPhysically(tagId);
			return "사용 이력이 없는 서브태그가 삭제되었습니다.";
		} else {
			throw new IllegalArgumentException("올바르지 않은 태그 구분입니다.");
		}
	}

	private String validateTagName(String tagName) {
		String clean = (tagName == null) ? "" : tagName.trim();
		if (clean.isEmpty() || clean.length() > 30) {
			throw new IllegalArgumentException("태그명은 1~30자 이내로 입력해주세요.");
		}
		return clean;
	}
}
