package kr.ac.kopo.util;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

public class JDBCClose {

	public static void close(Connection conn, Statement stmt) {
		close(stmt);
		close(conn);
	}

	public static void close(Connection conn, Statement stmt, ResultSet rs) {
		close(stmt, rs);
		close(conn);
	}

	public static void close(Statement stmt, ResultSet rs) {
		if (rs != null) {
			try {
				rs.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		close(stmt);
	}

	public static void close(Statement stmt) {
		if (stmt != null) {
			try {
				stmt.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	public static void close(Connection conn) {
		if (conn != null) {
			try {
				if (!conn.getAutoCommit()) {
					conn.setAutoCommit(true);
				}
				conn.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}
}
