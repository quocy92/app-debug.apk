package com.lichamviet.app;

import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;

/** Thuật toán âm lịch Việt Nam (Hồ Ngọc Đức), múi giờ +7. */
final class Lunar {
    static final String[] CAN = {"Giáp","Ất","Bính","Đinh","Mậu","Kỷ","Canh","Tân","Nhâm","Quý"};
    static final String[] CHI = {"Tý","Sửu","Dần","Mão","Thìn","Tỵ","Ngọ","Mùi","Thân","Dậu","Tuất","Hợi"};
    static final String[] DOW = {"Chủ nhật","Thứ hai","Thứ ba","Thứ tư","Thứ năm","Thứ sáu","Thứ bảy"};
    static final double TZ = 7.0 / 24;
    static final Map<String, String> SOLAR = new HashMap<>();
    static final Map<String, String> LUNAR = new HashMap<>();
    static {
        String[][] s = {{"1/1","Tết Dương lịch"},{"14/2","Valentine"},{"8/3","Quốc tế Phụ nữ"},{"30/4","Giải phóng miền Nam"},
            {"1/5","Quốc tế Lao động"},{"1/6","Quốc tế Thiếu nhi"},{"2/9","Quốc khánh"},{"20/10","Phụ nữ Việt Nam"},
            {"20/11","Nhà giáo Việt Nam"},{"24/12","Đêm Giáng sinh"},{"25/12","Giáng sinh"}};
        String[][] l = {{"1/1","Tết Nguyên Đán"},{"15/1","Rằm tháng Giêng"},{"3/3","Tết Hàn thực"},{"10/3","Giỗ Tổ Hùng Vương"},
            {"15/4","Phật Đản"},{"5/5","Tết Đoan Ngọ"},{"15/7","Vu Lan"},{"15/8","Tết Trung thu"},{"23/12","Ông Táo chầu trời"}};
        for (String[] x : s) SOLAR.put(x[0], x[1]);
        for (String[] x : l) LUNAR.put(x[0], x[1]);
    }

    static int INT(double x) { return (int) Math.floor(x); }

    static int jdFromDate(int dd, int mm, int yy) {
        int a = INT((14 - mm) / 12.0), y = yy + 4800 - a, m = mm + 12 * a - 3;
        int jd = dd + INT((153 * m + 2) / 5.0) + 365 * y + INT(y / 4.0) - INT(y / 100.0) + INT(y / 400.0) - 32045;
        if (jd < 2299161) jd = dd + INT((153 * m + 2) / 5.0) + 365 * y + INT(y / 4.0) - 32083;
        return jd;
    }

    static double newMoon(int k) {
        double T = k / 1236.85, T2 = T * T, T3 = T2 * T, dr = Math.PI / 180;
        double J = 2415020.75933 + 29.53058868 * k + 0.0001178 * T2 - 0.000000155 * T3
                + 0.00033 * Math.sin((166.56 + 132.87 * T - 0.009173 * T2) * dr);
        double M = 359.2242 + 29.10535608 * k - 0.0000333 * T2 - 0.00000347 * T3;
        double Mp = 306.0253 + 385.81691806 * k + 0.0107306 * T2 + 0.00001236 * T3;
        double F = 21.2964 + 390.67050646 * k - 0.0016528 * T2 - 0.00000239 * T3;
        double C = (0.1734 - 0.000393 * T) * Math.sin(M * dr) + 0.0021 * Math.sin(2 * dr * M)
                - 0.4068 * Math.sin(Mp * dr) + 0.0161 * Math.sin(dr * 2 * Mp) - 0.0004 * Math.sin(dr * 3 * Mp)
                + 0.0104 * Math.sin(dr * 2 * F) - 0.0051 * Math.sin(dr * (M + Mp)) - 0.0074 * Math.sin(dr * (M - Mp))
                + 0.0004 * Math.sin(dr * (2 * F + M)) - 0.0004 * Math.sin(dr * (2 * F - M))
                - 0.0006 * Math.sin(dr * (2 * F + Mp)) + 0.0010 * Math.sin(dr * (2 * F - Mp))
                + 0.0005 * Math.sin(dr * (2 * Mp + M));
        double dt = T < -11 ? 0.001 + 0.000839 * T + 0.0002261 * T2 - 0.00000845 * T3 - 0.000000081 * T * T3
                : -0.000278 + 0.000265 * T + 0.000262 * T2;
        return J + C - dt;
    }

    static double sunLong(double jdn) {
        double T = (jdn - 2451545.0) / 36525, T2 = T * T, dr = Math.PI / 180;
        double M = 357.5291 + 35999.0503 * T - 0.0001559 * T2 - 0.00000048 * T * T2;
        double L0 = 280.46645 + 36000.76983 * T + 0.0003032 * T2;
        double DL = (1.9146 - 0.004817 * T - 0.000014 * T2) * Math.sin(dr * M)
                + (0.019993 - 0.000101 * T) * Math.sin(dr * 2 * M) + 0.00029 * Math.sin(dr * 3 * M);
        double L = (L0 + DL) * dr;
        return L - Math.PI * 2 * INT(L / (Math.PI * 2));
    }

    static int sunSeg(double jd, int n) { return INT(sunLong(jd - 0.5 - TZ) / Math.PI * n); }
    static int nmDay(int k) { return INT(newMoon(k) + 0.5 + TZ); }

    static int month11(int yy) {
        int off = jdFromDate(31, 12, yy) - 2415021;
        int k = INT(off / 29.530588853);
        int nm = nmDay(k);
        if (sunSeg(nm, 6) >= 9) nm = nmDay(k - 1);
        return nm;
    }

    static int leapOff(int a11) {
        int k = INT((a11 - 2415021.076998695) / 29.530588853 + 0.5);
        int last, i = 1, arc = sunSeg(nmDay(k + i), 6);
        do { last = arc; i++; arc = sunSeg(nmDay(k + i), 6); } while (arc != last && i < 14);
        return i - 1;
    }

    /** Trả về {ngày âm, tháng âm, năm âm, nhuận(0/1), jd}. */
    static int[] s2l(int dd, int mm, int yy) {
        int dn = jdFromDate(dd, mm, yy);
        int k = INT((dn - 2415021.076998695) / 29.530588853);
        int ms = nmDay(k + 1);
        if (ms > dn) ms = nmDay(k);
        int a11 = month11(yy), b11 = a11, ly;
        if (a11 >= ms) { ly = yy; a11 = month11(yy - 1); } else { ly = yy + 1; b11 = month11(yy + 1); }
        int ld = dn - ms + 1, diff = INT((ms - a11) / 29.0), leap = 0, lm = diff + 11;
        if (b11 - a11 > 365) {
            int lo = leapOff(a11);
            if (diff >= lo) { lm = diff + 10; if (diff == lo) leap = 1; }
        }
        if (lm > 12) lm -= 12;
        if (lm >= 11 && diff < 4) ly -= 1;
        return new int[]{ld, lm, ly, leap, dn};
    }

    static int[] of(Calendar c) {
        return s2l(c.get(Calendar.DAY_OF_MONTH), c.get(Calendar.MONTH) + 1, c.get(Calendar.YEAR));
    }

    static String yearCC(int y) { return CAN[(y + 6) % 10] + " " + CHI[(y + 8) % 12]; }
    static String dayCC(int jd) { return CAN[(jd + 9) % 10] + " " + CHI[(jd + 1) % 12]; }
    static String dow(Calendar c) { return DOW[c.get(Calendar.DAY_OF_WEEK) - 1]; }

    static String holiday(Calendar c) {
        int[] l = of(c);
        String s = SOLAR.get(c.get(Calendar.DAY_OF_MONTH) + "/" + (c.get(Calendar.MONTH) + 1));
        if (s != null) return s;
        return l[3] == 0 ? LUNAR.get(l[0] + "/" + l[1]) : null;
    }

    /** Sự kiện gần nhất kể từ hôm nay: {tên, số ngày còn lại} hoặc null. */
    static String[] next(Calendar today) {
        for (int i = 0; i < 400; i++) {
            Calendar c = (Calendar) today.clone();
            c.add(Calendar.DAY_OF_YEAR, i);
            String h = holiday(c);
            if (h != null) return new String[]{h, String.valueOf(i)};
        }
        return null;
    }
}
