# GoodGoods 데이터베이스 설계서 및 ERD (개체-관계도)

> **문서 번호**: `DOC-DB-02`  
> **대상 DBMS**: Oracle AI Database 26ai Free (`jdbc:oracle:thin:@localhost:1521/FREE`)  
> **관련 스크립트**: [프로젝트.sql](../프로젝트.sql) / **상세 컬럼 명세**: [02_DB설계서_테이블정의서.xlsx](./02_DB설계서_테이블정의서.xlsx)

---

## 1. 데이터베이스 설계 원칙

1. **제3정규형(3NF) 기반 정규화 및 다중 매핑 분리**
   - 굿즈(`GOODS`)는 반드시 **1개의 핵심 장르(`MAIN_TAGS`)** 를 가지도록 `GOODS.main_tag_id NOT NULL FK`로 설계하고, 여러 개의 세부 품목(`SUB_TAGS`)을 자유롭게 가질 수 있도록 교차 테이블 **`GOODS_SUB_TAGS` (`N:M` 해소)** 로 분리했습니다.
   - 회원의 비선호 장르 숨김 설정(`USER_BLOCKED_TAGS`)과 관심 굿즈 찜(`WISHLIST`) 역시 각각 `(user_id, main_tag_id)`, `(user_id, goods_id)` 복합 기본키(Composite PK)로 설계하여 중복 저장을 원천 방지했습니다.
2. **거래 이력 보존을 위한 상태값(논리 삭제) 설계**
   - 회원 탈퇴 시 기존 주문·판매·리뷰 참조 무결성이 깨지지 않도록 물리 삭제 대신 `USERS.status = 'WITHDRAWN'`으로 전환합니다.
   - 이미 주문 내역(`ORDER_ITEMS`)이 존재하는 굿즈를 판매자가 삭제할 때도 `GOODS.status = 'STOPPED'`로 전환하여 구매자의 과거 구매 내역 조회를 보장합니다.
3. **주문 시점 단가 스냅샷 및 개별 항목 배송 관리**
   - 합포장 주문(여러 크리에이터의 굿즈를 한 번에 결제)을 지원하기 위해 주문 마스터(`ORDERS`)와 주문 상세(`ORDER_ITEMS`)를 분리하고, 주문 이후 상품 가격이 변동되더라도 결제 당시 금액이 보존되도록 `ORDER_ITEMS.unit_price`와 `seller_id`를 함께 기록합니다.
4. **구매 확정 후기 무결성 보장**
   - `REVIEWS.order_item_id`에 `UNIQUE + NOT NULL + FK` 제약조건을 부여하여, 실제 배송 완료된 주문 항목당 **딱 1회만** 후기를 작성할 수 있도록 DB 수준에서 강제합니다.

---

## 2. 전체 ERD (Entity-Relationship Diagram)

```mermaid
erDiagram
    USERS ||--o{ USER_BLOCKED_TAGS : "숨김 장르 설정"
    MAIN_TAGS ||--o{ USER_BLOCKED_TAGS : "차단 대상 장르"

    USERS ||--o{ GOODS : "판매 등록 (seller_id)"
    MAIN_TAGS ||--o{ GOODS : "핵심 장르 분류"

    GOODS ||--o{ GOODS_SUB_TAGS : "품목 매핑"
    SUB_TAGS ||--o{ GOODS_SUB_TAGS : "세부 품목 분류"

    USERS ||--o{ WISHLIST : "관심 굿즈 찜"
    GOODS ||--o{ WISHLIST : "찜 대상 상품"

    USERS ||--o{ CART : "장바구니 담기"
    GOODS ||--o{ CART : "담긴 상품"

    USERS ||--o{ ORDERS : "주문 생성 (buyer_id)"
    ORDERS ||--|{ ORDER_ITEMS : "주문 상세 항목"
    GOODS ||--o{ ORDER_ITEMS : "주문된 굿즈"
    USERS ||--o{ ORDER_ITEMS : "판매자 귀속 (seller_id)"

    ORDER_ITEMS ||--o| REVIEWS : "항목당 1회 후기 (UK)"
    GOODS ||--o{ REVIEWS : "상품별 후기 집계"
    USERS ||--o{ REVIEWS : "후기 작성자 (writer_id)"

    MAIN_TAGS ||--o{ EVENTS : "연관 장르 기획전 (선택)"

    USERS {
        NUMBER user_id PK "회원 고유번호 (seq_users_id)"
        VARCHAR2 login_id UK "로그인 아이디"
        VARCHAR2 password "SHA-256 해시 비밀번호"
        VARCHAR2 salt "개인별 암호화 Salt"
        VARCHAR2 nickname "닉네임 (판매자명 겸용)"
        VARCHAR2 email "이메일"
        VARCHAR2 phone "연락처"
        VARCHAR2 address "기본 배송지"
        VARCHAR2 role "USER / ADMIN"
        VARCHAR2 status "ACTIVE / SUSPENDED / WITHDRAWN"
        DATE reg_date "가입일시"
    }

    MAIN_TAGS {
        NUMBER main_tag_id PK "장르 번호 (seq_main_tags_id)"
        VARCHAR2 tag_name UK "장르명 (애니메이션, 게임 등)"
        CHAR use_yn "사용 여부 (Y / N)"
        DATE reg_date "등록일시"
    }

    SUB_TAGS {
        NUMBER sub_tag_id PK "품목 번호 (seq_sub_tags_id)"
        VARCHAR2 tag_name UK "품목명 (아크릴스탠드, 키링 등)"
        CHAR use_yn "사용 여부 (Y / N)"
        DATE reg_date "등록일시"
    }

    USER_BLOCKED_TAGS {
        NUMBER user_id PK,FK "회원 고유번호"
        NUMBER main_tag_id PK,FK "숨김 장르 번호"
        DATE reg_date "설정일시"
    }

    GOODS {
        NUMBER goods_id PK "굿즈 번호 (seq_goods_id)"
        NUMBER seller_id FK "판매자 회원번호"
        NUMBER main_tag_id FK "장르 번호 (1개 필수)"
        VARCHAR2 goods_name "굿즈 상품명"
        VARCHAR2 description "상세 설명"
        NUMBER price "판매 단가 (>= 0)"
        NUMBER stock "재고 수량 (>= 0)"
        VARCHAR2 image_path "저장 이미지 웹 경로"
        VARCHAR2 orig_image_name "원본 이미지 파일명"
        VARCHAR2 status "ON_SALE / STOPPED / BLIND"
        NUMBER view_cnt "조회수"
        DATE reg_date "등록일시"
    }

    GOODS_SUB_TAGS {
        NUMBER goods_id PK,FK "굿즈 번호 (ON DELETE CASCADE)"
        NUMBER sub_tag_id PK,FK "품목 번호"
    }

    WISHLIST {
        NUMBER user_id PK,FK "회원 고유번호"
        NUMBER goods_id PK,FK "굿즈 번호 (ON DELETE CASCADE)"
        DATE reg_date "찜 등록일시"
    }

    CART {
        NUMBER cart_id PK "장바구니 번호 (seq_cart_id)"
        NUMBER user_id FK "회원 고유번호 (UK 복합)"
        NUMBER goods_id FK "굿즈 번호 (UK 복합, CASCADE)"
        NUMBER quantity "담은 수량 (>= 1)"
        DATE reg_date "담은 일시"
    }

    ORDERS {
        NUMBER order_id PK "주문 번호 (seq_orders_id)"
        NUMBER buyer_id FK "구매자 회원번호"
        VARCHAR2 receiver_name "수령인 성함"
        VARCHAR2 receiver_phone "수령인 연락처"
        VARCHAR2 delivery_address "배송지 주소"
        VARCHAR2 delivery_memo "배송 요청 메모"
        NUMBER total_amount "총 주문 금액"
        VARCHAR2 order_status "ACTIVE / CANCELLED"
        DATE order_date "주문일시"
    }

    ORDER_ITEMS {
        NUMBER order_item_id PK "주문항목 번호 (seq_order_items_id)"
        NUMBER order_id FK "상위 주문 번호"
        NUMBER goods_id FK "주문 굿즈 번호"
        NUMBER seller_id FK "판매자 회원번호"
        NUMBER quantity "주문 수량 (>= 1)"
        NUMBER unit_price "주문 당시 단가"
        VARCHAR2 item_status "PAID / PREPARING / SHIPPING / DELIVERED / CANCELLED"
        DATE reg_date "생성일시"
    }

    REVIEWS {
        NUMBER review_id PK "후기 번호 (seq_reviews_id)"
        NUMBER order_item_id UK,FK "주문항목 번호 (1:1 제한)"
        NUMBER goods_id FK "대상 굿즈 번호"
        NUMBER writer_id FK "작성자 회원번호"
        NUMBER rating "별점 (1 ~ 5)"
        VARCHAR2 content "구매 후기 내용"
        DATE reg_date "작성일시"
    }

    EVENTS {
        NUMBER event_id PK "이벤트 번호 (seq_events_id)"
        VARCHAR2 title "이벤트 제목"
        VARCHAR2 subtitle "한 줄 요약 소개"
        VARCHAR2 badge_text "분류 배지명"
        VARCHAR2 content "이벤트 상세 본문"
        VARCHAR2 banner_image "배너 이미지 경로"
        NUMBER main_tag_id FK "연관 추천 장르 (Nullable)"
        VARCHAR2 period_text "진행 기간 안내"
        VARCHAR2 status "ACTIVE / ENDED"
        NUMBER view_cnt "조회수"
        DATE reg_date "등록일시"
    }
```

---

## 3. 테이블 간 주요 관계 및 참조 무결성 요약

| 상위(부모) 테이블 | 하위(자식) 테이블 | 관계 차수 | 외래키(FK) 컬럼 | 삭제/무결성 정책 |
| :--- | :--- | :---: | :--- | :--- |
| `USERS` | `USER_BLOCKED_TAGS` | `1 : N` | `user_id` | 회원 탈퇴 시 논리 탈퇴(`WITHDRAWN`)로 이력 유지 |
| `MAIN_TAGS` | `USER_BLOCKED_TAGS` | `1 : N` | `main_tag_id` | 사용 중 장르 삭제 제한(`use_yn = 'N'` 전환) |
| `USERS` | `GOODS` | `1 : N` | `seller_id` | 탈퇴 시 판매중 상품 `STOPPED` 자동 전환 |
| `MAIN_TAGS` | `GOODS` | `1 : N` | `main_tag_id` | 상품당 핵심 장르 1개 필수 지정 |
| `GOODS` | `GOODS_SUB_TAGS` | `1 : N` | `goods_id` | `ON DELETE CASCADE` (미거래 상품 물리 삭제 시 연쇄 정리) |
| `SUB_TAGS` | `GOODS_SUB_TAGS` | `1 : N` | `sub_tag_id` | 사용 중 품목 삭제 제한(`use_yn = 'N'` 전환) |
| `GOODS` | `WISHLIST`, `CART` | `1 : N` | `goods_id` | `ON DELETE CASCADE` / `BLIND` 전환 시 장바구니 정리 |
| `USERS` | `ORDERS` | `1 : N` | `buyer_id` | 구매자 주문 이력 영구 보존 |
| `ORDERS` | `ORDER_ITEMS` | `1 : N` | `order_id` | 전 항목 취소 시 상위 주문 `CANCELLED` 동기화 |
| `ORDER_ITEMS` | `REVIEWS` | `1 : 0..1` | `order_item_id` | `UNIQUE` 제약으로 배송완료 항목당 후기 1회만 허용 |
| `MAIN_TAGS` | `EVENTS` | `1 : N` | `main_tag_id` | `NULL` 허용 (`NULL`일 경우 전체 인기 굿즈 추천 연동) |

---

## 4. 시퀀스 및 성능 최적화 인덱스 목록

### 시퀀스 (9개)
- `seq_users_id`, `seq_main_tags_id`, `seq_sub_tags_id`, `seq_goods_id`, `seq_cart_id`, `seq_orders_id`, `seq_order_items_id`, `seq_reviews_id`, `seq_events_id` (모두 `NOCACHE` 적용으로 번호 건너뜀 방지)

### 인덱스 (5개)
- `idx_goods_main_status` : `GOODS(main_tag_id, status)` — 장르 탐색 및 숨김 장르(`NOT IN`) + 판매중(`ON_SALE`) 필터링 속도 최적화
- `idx_goods_seller` : `GOODS(seller_id)` — 판매자 본인 상품 조회 및 탈퇴 시 일괄 판매종료 처리 최적화
- `idx_oi_order` : `ORDER_ITEMS(order_id)` — 구매 내역 주문별 상세 품목 조인 최적화
- `idx_oi_seller` : `ORDER_ITEMS(seller_id)` — 크리에이터 판매 주문 관리 및 개인 판매액 집계 최적화
- `idx_rev_goods` : `REVIEWS(goods_id)` — 굿즈 카드별 평균 별점·후기 수 서브쿼리 및 상세 후기 목록 조회 최적화
