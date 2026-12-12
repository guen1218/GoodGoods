package kr.ac.kopo.event.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import kr.ac.kopo.event.vo.EventVO;
import kr.ac.kopo.util.ConnectionFactory;
import kr.ac.kopo.util.JDBCClose;

public class EventDAOImpl implements EventDAO {

	private static volatile boolean schemaChecked = false;

	private void ensureInitialized() {
		if (schemaChecked) {
			return;
		}
		synchronized (EventDAOImpl.class) {
			if (schemaChecked) {
				return;
			}
			Connection conn = null;
			PreparedStatement pstmt = null;
			ResultSet rs = null;
			Statement stmt = null;
			try {
				conn = new ConnectionFactory().getConnection();
				if (conn == null) {
					return;
				}
				pstmt = conn.prepareStatement("SELECT COUNT(*) FROM USER_TABLES WHERE TABLE_NAME = 'EVENTS'");
				rs = pstmt.executeQuery();
				boolean exists = rs.next() && rs.getInt(1) > 0;
				if (!exists) {
					stmt = conn.createStatement();
					try {
						stmt.execute("CREATE SEQUENCE seq_events_id NOCACHE");
					} catch (Exception ignore) {
						// 이미 시퀀스가 존재하는 경우 무시
					}
					stmt.execute(
						"CREATE TABLE EVENTS (" +
						"  event_id NUMBER(10) PRIMARY KEY, " +
						"  title VARCHAR2(200) NOT NULL, " +
						"  subtitle VARCHAR2(400) NOT NULL, " +
						"  badge_text VARCHAR2(60) DEFAULT 'SPECIAL EVENT' NOT NULL, " +
						"  content VARCHAR2(4000) NOT NULL, " +
						"  banner_image VARCHAR2(500), " +
						"  main_tag_id NUMBER(10), " +
						"  period_text VARCHAR2(120) NOT NULL, " +
						"  status VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL CONSTRAINT chk_events_status CHECK (status IN ('ACTIVE', 'ENDED')), " +
						"  view_cnt NUMBER(10) DEFAULT 0 NOT NULL, " +
						"  reg_date DATE DEFAULT SYSDATE NOT NULL, " +
						"  CONSTRAINT fk_events_main_tag FOREIGN KEY (main_tag_id) REFERENCES MAIN_TAGS(main_tag_id)" +
						")"
					);
					seedInitialEvents(conn);
				}
				schemaChecked = true;
			} catch (Exception e) {
				e.printStackTrace();
			} finally {
				if (stmt != null) {
					try {
						stmt.close();
					} catch (Exception ignore) {
					}
				}
				JDBCClose.close(conn, pstmt, rs);
			}
		}
	}

	private void seedInitialEvents(Connection conn) throws Exception {
		String sql = "INSERT INTO EVENTS (event_id, title, subtitle, badge_text, content, banner_image, main_tag_id, period_text, status, view_cnt) "
				+ "VALUES (seq_events_id.NEXTVAL, ?, ?, ?, ?, ?, NULL, ?, 'ACTIVE', ?)";
		try (PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, "GoodGoods 첫 만남 웰컴 위크 · 전 상품 무료배송");
			ps.setString(2, "가입 즉시 좋아하는 작가님의 굿즈 구매부터 내 창작 굿즈 판매까지! 웰컴 위크 기간 동안 수량 제한 없이 전 상품 무료배송 혜택을 드립니다.");
			ps.setString(3, "웰컴 무료배송");
			ps.setString(4, "안녕하세요, 취향 맞춤 크리에이터 굿즈 마켓 GoodGoods입니다!\n\n오픈 기념 웰컴 위크 기간 동안 GoodGoods의 모든 굿즈를 배송비 부담 없이 만나보실 수 있습니다.\n\n[혜택 안내]\n1. 전 회원·전 상품 주문 금액에 관계없이 무료배송 자동 적용\n2. 회원가입 즉시 별도 입점 심사 없이 나만의 굿즈 판매 등록 가능\n3. 보고 싶지 않은 장르는 [장르 탐색 > 숨길 장르 설정] 또는 [유저 설정]에서 가볍게 숨기고 내 취향 굿즈만 모아보기 가능\n\n지금 아래 추천 인기 굿즈들을 둘러보고 설레는 첫 덕질 쇼핑을 시작해 보세요!");
			ps.setString(5, "/upload/event_01.jpg");
			ps.setString(6, "2026.12.01 ~ 2026.12.31");
			ps.setInt(7, 164);
			ps.executeUpdate();

			ps.setString(1, "2026 겨울 데스크테리어 페어 · 인기 아크릴 & 키링 컬렉션");
			ps.setString(2, "책상과 가방을 최애로 가득 채울 영롱한 아크릴 디오라마, 10cm 솜인형 키링, 홀로그램 포카홀더 인기작을 한자리에서 만나보세요.");
			ps.setString(3, "시즌 기획전");
			ps.setString(4, "평범한 책상과 백팩을 나만의 최애 공간으로 바꿔줄 2026 겨울 데스크테리어 & 백꾸(가방 꾸미기) 특별 기획전입니다.\n\n[큐레이션 포인트]\n- 조명 아래 더욱 선명하게 빛나는 양면 UV 인쇄 & 포일 스탬핑 아크릴스탠드\n- 가방 어디에나 포인트를 더해줄 10cm 마스코트 키링과 아크릴 쉐이커 키링\n- 소중한 포토카드를 안전하고 귀엽게 보관하는 플러피 포카홀더\n\n크리에이터들이 정성껏 준비한 소량 제작 한정 굿즈를 품절 전에 확인해 보세요!");
			ps.setString(5, "/upload/event_02.jpg");
			ps.setString(6, "2026.12.05 ~ 2027.01.15");
			ps.setInt(7, 128);
			ps.executeUpdate();

			ps.setString(1, "내 책상 위 최애 자랑! 정성 가득 구매 후기 이벤트");
			ps.setString(2, "배송 완료 후 마이페이지에서 생생한 구매 후기와 별점을 남겨주시면 매주 베스트 후기를 선정해 감사의 선물을 전해드립니다.");
			ps.setString(3, "후기 이벤트");
			ps.setString(4, "기다리던 굿즈를 무사히 받아보셨나요? 작가님들에게 큰 힘이 되는 따뜻한 구매 후기를 남겨주세요!\n\n[참여 방법]\n1. 마음에 드는 굿즈를 주문하고 배송 완료 상태가 될 때까지 설레는 마음으로 기다리기\n2. 상단 [마이페이지 > 구매 내역]에서 [후기 작성] 버튼을 눌러 별점과 솔직한 감상 남기기\n3. 정성스러운 후기를 남겨주신 분들 중 매주 금요일 베스트 리뷰어를 선정해 스페셜 굿즈 기프트 박스를 보내드립니다.\n\n실제 구매자만 작성할 수 있는 믿을 수 있는 후기로 더 즐거운 굿즈 문화를 함께 만들어가요!");
			ps.setString(5, "/upload/event_03.jpg");
			ps.setString(6, "2026.12.10 ~ 2026.12.31");
			ps.setInt(7, 93);
			ps.executeUpdate();
		}
	}

	@Override
	public List<EventVO> findActiveEventsForBanner(int limit) {
		ensureInitialized();
		List<EventVO> list = new ArrayList<>();
		String sql = "SELECT e.event_id, e.title, e.subtitle, e.badge_text, e.content, e.banner_image, "
				+ "          e.main_tag_id, m.tag_name AS main_tag_name, e.period_text, e.status, e.view_cnt, "
				+ "          TO_CHAR(e.reg_date, 'YYYY-MM-DD') AS reg_date "
				+ "     FROM EVENTS e "
				+ "     LEFT JOIN MAIN_TAGS m ON e.main_tag_id = m.main_tag_id "
				+ "    WHERE e.status = 'ACTIVE' "
				+ "    ORDER BY e.event_id ASC "
				+ "    FETCH FIRST ? ROWS ONLY";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, limit);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(mapRow(rs));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public List<EventVO> findEventList(String statusFilter) {
		ensureInitialized();
		List<EventVO> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder();
		sql.append("SELECT e.event_id, e.title, e.subtitle, e.badge_text, e.content, e.banner_image, ");
		sql.append("       e.main_tag_id, m.tag_name AS main_tag_name, e.period_text, e.status, e.view_cnt, ");
		sql.append("       TO_CHAR(e.reg_date, 'YYYY-MM-DD') AS reg_date ");
		sql.append("  FROM EVENTS e ");
		sql.append("  LEFT JOIN MAIN_TAGS m ON e.main_tag_id = m.main_tag_id ");
		boolean filterByStatus = ("ACTIVE".equals(statusFilter) || "ENDED".equals(statusFilter));
		if (filterByStatus) {
			sql.append(" WHERE e.status = ? ");
		}
		sql.append(" ORDER BY CASE WHEN e.status = 'ACTIVE' THEN 0 ELSE 1 END, e.event_id DESC ");

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return list;
			}
			pstmt = conn.prepareStatement(sql.toString());
			if (filterByStatus) {
				pstmt.setString(1, statusFilter);
			}
			rs = pstmt.executeQuery();
			while (rs.next()) {
				list.add(mapRow(rs));
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return list;
	}

	@Override
	public EventVO findById(int eventId) {
		ensureInitialized();
		String sql = "SELECT e.event_id, e.title, e.subtitle, e.badge_text, e.content, e.banner_image, "
				+ "          e.main_tag_id, m.tag_name AS main_tag_name, e.period_text, e.status, e.view_cnt, "
				+ "          TO_CHAR(e.reg_date, 'YYYY-MM-DD') AS reg_date "
				+ "     FROM EVENTS e "
				+ "     LEFT JOIN MAIN_TAGS m ON e.main_tag_id = m.main_tag_id "
				+ "    WHERE e.event_id = ?";

		Connection conn = null;
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return null;
			}
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, eventId);
			rs = pstmt.executeQuery();
			if (rs.next()) {
				return mapRow(rs);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt, rs);
		}
		return null;
	}

	@Override
	public void incrementViewCount(int eventId) {
		ensureInitialized();
		String sql = "UPDATE EVENTS SET view_cnt = view_cnt + 1 WHERE event_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			if (conn == null) {
				return;
			}
			pstmt = conn.prepareStatement(sql);
			pstmt.setInt(1, eventId);
			pstmt.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	@Override
	public int insertEvent(EventVO vo) throws Exception {
		ensureInitialized();
		Connection conn = null;
		PreparedStatement seqPs = null;
		PreparedStatement insPs = null;
		ResultSet rs = null;
		try {
			conn = new ConnectionFactory().getConnection();
			seqPs = conn.prepareStatement("SELECT seq_events_id.NEXTVAL FROM DUAL");
			rs = seqPs.executeQuery();
			int newId = 1;
			if (rs.next()) {
				newId = rs.getInt(1);
			}

			String sql = "INSERT INTO EVENTS (event_id, title, subtitle, badge_text, content, banner_image, main_tag_id, period_text, status) "
					+ "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
			insPs = conn.prepareStatement(sql);
			insPs.setInt(1, newId);
			insPs.setString(2, vo.getTitle());
			insPs.setString(3, vo.getSubtitle());
			insPs.setString(4, vo.getBadgeText());
			insPs.setString(5, vo.getContent());
			insPs.setString(6, vo.getBannerImage());
			if (vo.getMainTagId() != null && vo.getMainTagId() > 0) {
				insPs.setInt(7, vo.getMainTagId());
			} else {
				insPs.setNull(7, Types.NUMERIC);
			}
			insPs.setString(8, vo.getPeriodText());
			insPs.setString(9, (vo.getStatus() == null || vo.getStatus().isEmpty()) ? "ACTIVE" : vo.getStatus());
			insPs.executeUpdate();
			return newId;
		} finally {
			if (insPs != null) {
				try {
					insPs.close();
				} catch (Exception ignore) {
				}
			}
			JDBCClose.close(conn, seqPs, rs);
		}
	}

	@Override
	public void updateEventStatus(int eventId, String status) throws Exception {
		ensureInitialized();
		String sql = "UPDATE EVENTS SET status = ? WHERE event_id = ?";
		Connection conn = null;
		PreparedStatement pstmt = null;
		try {
			conn = new ConnectionFactory().getConnection();
			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, status);
			pstmt.setInt(2, eventId);
			pstmt.executeUpdate();
		} finally {
			JDBCClose.close(conn, pstmt);
		}
	}

	private EventVO mapRow(ResultSet rs) throws Exception {
		EventVO vo = new EventVO();
		vo.setEventId(rs.getInt("event_id"));
		vo.setTitle(rs.getString("title"));
		vo.setSubtitle(rs.getString("subtitle"));
		vo.setBadgeText(rs.getString("badge_text"));
		vo.setContent(rs.getString("content"));
		vo.setBannerImage(rs.getString("banner_image"));
		int mId = rs.getInt("main_tag_id");
		if (!rs.wasNull()) {
			vo.setMainTagId(mId);
		}
		vo.setMainTagName(rs.getString("main_tag_name"));
		vo.setPeriodText(rs.getString("period_text"));
		vo.setStatus(rs.getString("status"));
		vo.setViewCnt(rs.getInt("view_cnt"));
		vo.setRegDate(rs.getString("reg_date"));
		return vo;
	}
}
