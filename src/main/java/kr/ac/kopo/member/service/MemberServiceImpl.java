package kr.ac.kopo.member.service;

import java.sql.Connection;
import java.util.List;
import java.util.regex.Pattern;

import kr.ac.kopo.member.dao.MemberDAO;
import kr.ac.kopo.member.dao.MemberDAOImpl;
import kr.ac.kopo.member.vo.MemberVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;
import kr.ac.kopo.util.PasswordUtil;

public class MemberServiceImpl implements MemberService {

	private static final Pattern LOGIN_ID_PATTERN = Pattern.compile("^[a-z0-9]{4,20}$");
	private static final Pattern PASSWORD_PATTERN = Pattern.compile("^(?=.*[A-Za-z])(?=.*\\d).{8,30}$");
	private static final Pattern EMAIL_PATTERN = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");

	private final MemberDAO memberDao;

	public MemberServiceImpl() {
		this.memberDao = new MemberDAOImpl();
	}

	@Override
	public boolean isLoginIdAvailable(String loginId) {
		if (loginId == null || !LOGIN_ID_PATTERN.matcher(loginId.trim()).matches()) {
			return false;
		}
		return !memberDao.existsByLoginId(loginId.trim());
	}

	@Override
	public void registerMember(MemberVO member, String rawPassword) throws Exception {
		if (member == null) {
			throw new IllegalArgumentException("회원 정보가 올바르지 않습니다.");
		}

		String loginId = trimOrEmpty(member.getLoginId());
		String nickname = trimOrEmpty(member.getNickname());
		String email = trimOrEmpty(member.getEmail());
		String phone = trimOrEmpty(member.getPhone());
		String address = trimOrEmpty(member.getAddress());

		if (!LOGIN_ID_PATTERN.matcher(loginId).matches()) {
			throw new IllegalArgumentException("아이디는 영문 소문자와 숫자 조합 4~20자로 입력해주세요.");
		}
		if (rawPassword == null || !PASSWORD_PATTERN.matcher(rawPassword).matches()) {
			throw new IllegalArgumentException("비밀번호는 영문과 숫자를 포함하여 8~30자로 입력해주세요.");
		}
		if (nickname.isEmpty() || nickname.length() > 30) {
			throw new IllegalArgumentException("닉네임은 1~30자 이내로 입력해주세요.");
		}
		if (!EMAIL_PATTERN.matcher(email).matches()) {
			throw new IllegalArgumentException("올바른 이메일 형식을 입력해주세요.");
		}
		if (phone.isEmpty()) {
			throw new IllegalArgumentException("연락처를 입력해주세요.");
		}
		if (address.isEmpty()) {
			throw new IllegalArgumentException("기본 배송지를 입력해주세요.");
		}
		if (memberDao.existsByLoginId(loginId)) {
			throw new IllegalArgumentException("이미 사용 중인 아이디입니다.");
		}

		String salt = PasswordUtil.generateSalt();
		String hashedPw = PasswordUtil.hashPassword(rawPassword, salt);

		member.setLoginId(loginId);
		member.setSalt(salt);
		member.setPassword(hashedPw);
		member.setNickname(nickname);
		member.setEmail(email);
		member.setPhone(phone);
		member.setAddress(address);

		memberDao.insertMember(member);
	}

	@Override
	public MemberVO login(String loginId, String rawPassword) {
		if (loginId == null || loginId.isBlank() || rawPassword == null || rawPassword.isEmpty()) {
			throw new IllegalArgumentException("아이디와 비밀번호를 모두 입력해주세요.");
		}

		MemberVO dbMember = memberDao.findByLoginId(loginId.trim());
		if (dbMember == null) {
			throw new IllegalArgumentException("아이디 또는 비밀번호가 일치하지 않습니다.");
		}

		if (!PasswordUtil.verify(rawPassword, dbMember.getSalt(), dbMember.getPassword())) {
			throw new IllegalArgumentException("아이디 또는 비밀번호가 일치하지 않습니다.");
		}

		if ("WITHDRAWN".equals(dbMember.getStatus())) {
			throw new IllegalArgumentException("탈퇴 처리된 계정입니다.");
		}
		if ("SUSPENDED".equals(dbMember.getStatus())) {
			throw new IllegalArgumentException("관리자에 의해 이용이 정지된 계정입니다.");
		}

		return sanitize(dbMember);
	}

	@Override
	public MemberVO getMemberById(int userId) {
		MemberVO dbMember = memberDao.findByUserId(userId);
		return sanitize(dbMember);
	}

	@Override
	public MemberVO updateMember(int userId, String currentPassword, MemberVO formVO, String newPassword) throws Exception {
		MemberVO dbMember = memberDao.findByUserId(userId);
		if (dbMember == null || !"ACTIVE".equals(dbMember.getStatus())) {
			throw new IllegalArgumentException("유효하지 않은 회원 계정입니다.");
		}

		if (currentPassword == null || !PasswordUtil.verify(currentPassword, dbMember.getSalt(), dbMember.getPassword())) {
			throw new IllegalArgumentException("현재 비밀번호가 일치하지 않습니다.");
		}

		String nickname = trimOrEmpty(formVO.getNickname());
		String email = trimOrEmpty(formVO.getEmail());
		String phone = trimOrEmpty(formVO.getPhone());
		String address = trimOrEmpty(formVO.getAddress());

		if (nickname.isEmpty() || nickname.length() > 30) {
			throw new IllegalArgumentException("닉네임은 1~30자 이내로 입력해주세요.");
		}
		if (!EMAIL_PATTERN.matcher(email).matches()) {
			throw new IllegalArgumentException("올바른 이메일 형식을 입력해주세요.");
		}
		if (phone.isEmpty() || address.isEmpty()) {
			throw new IllegalArgumentException("연락처와 기본 배송지를 모두 입력해주세요.");
		}

		MemberVO updateTarget = new MemberVO();
		updateTarget.setUserId(userId);
		updateTarget.setNickname(nickname);
		updateTarget.setEmail(email);
		updateTarget.setPhone(phone);
		updateTarget.setAddress(address);

		if (newPassword != null && !newPassword.isEmpty()) {
			if (!PASSWORD_PATTERN.matcher(newPassword).matches()) {
				throw new IllegalArgumentException("새 비밀번호는 영문과 숫자를 포함하여 8~30자로 입력해주세요.");
			}
			String newSalt = PasswordUtil.generateSalt();
			String newHash = PasswordUtil.hashPassword(newPassword, newSalt);
			updateTarget.setSalt(newSalt);
			updateTarget.setPassword(newHash);
			memberDao.updateMemberInfoWithPassword(updateTarget);
		} else {
			memberDao.updateMemberInfo(updateTarget);
		}

		return getMemberById(userId);
	}

	@Override
	public void withdrawMember(int userId, String currentPassword) throws Exception {
		MemberVO dbMember = memberDao.findByUserId(userId);
		if (dbMember == null || !"ACTIVE".equals(dbMember.getStatus())) {
			throw new IllegalArgumentException("유효하지 않은 회원 계정입니다.");
		}

		if (currentPassword == null || !PasswordUtil.verify(currentPassword, dbMember.getSalt(), dbMember.getPassword())) {
			throw new IllegalArgumentException("비밀번호가 일치하지 않아 탈퇴를 진행할 수 없습니다.");
		}

		Connection conn = null;
		try {
			conn = new ConnectionFactory().getConnection();
			conn.setAutoCommit(false);

			int activeCnt = memberDao.countActiveTransactionsByUser(conn, userId);
			if (activeCnt > 0) {
				throw new IllegalStateException("진행 중인 구매 또는 판매 주문(" + activeCnt + "건)이 존재하여 탈퇴할 수 없습니다.");
			}

			memberDao.withdrawMember(conn, userId);
			conn.commit();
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
	public List<MemberVO> searchMembersForAdmin(String keyword, String statusFilter) {
		return memberDao.findMembersForAdmin(keyword, statusFilter);
	}

	@Override
	public void changeMemberStatusByAdmin(int targetUserId, String newStatus) throws Exception {
		if (!"ACTIVE".equals(newStatus) && !"SUSPENDED".equals(newStatus)) {
			throw new IllegalArgumentException("변경 가능한 계정 상태는 ACTIVE(정상) 또는 SUSPENDED(정지)뿐입니다.");
		}
		MemberVO target = memberDao.findByUserId(targetUserId);
		if (target == null) {
			throw new IllegalArgumentException("존재하지 않는 회원입니다.");
		}
		if ("ADMIN".equals(target.getRole())) {
			throw new IllegalStateException("관리자 계정의 상태는 변경할 수 없습니다.");
		}
		if ("WITHDRAWN".equals(target.getStatus())) {
			throw new IllegalStateException("이미 탈퇴(WITHDRAWN) 처리된 회원의 상태는 변경할 수 없습니다.");
		}
		memberDao.updateMemberStatus(targetUserId, newStatus);
	}

	private MemberVO sanitize(MemberVO vo) {
		if (vo == null) {
			return null;
		}
		vo.setPassword(null);
		vo.setSalt(null);
		return vo;
	}

	private String trimOrEmpty(String str) {
		return (str == null) ? "" : str.trim();
	}
}
