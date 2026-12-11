package model;

import java.sql.Timestamp;

public class ThietKeIn {

    private int id;
    private String clb;
    private String tencauthu;
    private int soao;
    private String mua;
    private String mauAo;
    private String mauChu;
    private int giain;
    private String trangthai;
    private Timestamp ngaytao;

    public ThietKeIn() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getClb() { return clb; }
    public void setClb(String clb) { this.clb = clb; }
    public String getTencauthu() { return tencauthu; }
    public void setTencauthu(String tencauthu) { this.tencauthu = tencauthu; }
    public int getSoao() { return soao; }
    public void setSoao(int soao) { this.soao = soao; }
    public String getMua() { return mua; }
    public void setMua(String mua) { this.mua = mua; }
    public String getMauAo() { return mauAo; }
    public void setMauAo(String mauAo) { this.mauAo = mauAo; }
    public String getMauChu() { return mauChu; }
    public void setMauChu(String mauChu) { this.mauChu = mauChu; }
    public int getGiain() { return giain; }
    public void setGiain(int giain) { this.giain = giain; }
    public String getTrangthai() { return trangthai; }
    public void setTrangthai(String trangthai) { this.trangthai = trangthai; }
    public Timestamp getNgaytao() { return ngaytao; }
    public void setNgaytao(Timestamp ngaytao) { this.ngaytao = ngaytao; }

    public String getTenThietKe() {
        return clb + " in " + tencauthu;
    }

    public boolean isDangBan() {
        return "Đang bán".equals(trangthai);
    }
}

