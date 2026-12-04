import re
from datetime import date
from typing import Annotated, Literal

from pydantic import AwareDatetime, BaseModel, ConfigDict, Field, StringConstraints, field_validator, model_validator
from pydantic.alias_generators import to_camel


Id = Annotated[str, StringConstraints(min_length=1, max_length=20)]
SeatId = Annotated[str, StringConstraints(min_length=1, max_length=10)]
MovieName = Annotated[str, StringConstraints(min_length=1, max_length=200)]
Language = Annotated[str, StringConstraints(min_length=1, max_length=50)]
Duration = Annotated[int, Field(ge=45, le=300)]
MovieStatus = Literal["DANG_CHIEU", "SAP_CHIEU", "NGUNG_CHIEU"]
ShowStatus = Literal["DA_LEN_LICH", "DA_KET_THUC", "DA_HUY"]
Rating = Literal[0, 13, 16, 18]


class Input(BaseModel):
    model_config = ConfigDict(alias_generator=to_camel, populate_by_name=True,
                              extra="forbid", str_strip_whitespace=True)


class MovieFields(Input):
    ten_phim: MovieName
    thoi_luong_phut: Duration
    ngay_bat_dau_duoc_chieu: date
    ngay_ket_thuc_duoc_chieu: date
    trang_thai: MovieStatus
    ngon_ngu_goc: Language | None = None
    tuoi_toi_thieu: Rating | None = None
    tom_tat: str | None = None
    ngay_khoi_chieu: date | None = None
    poster_url: str | None = None
    trailer_url: str | None = None

    @field_validator("poster_url", "trailer_url")
    @classmethod
    def validate_url(cls, value: str | None):
        if value and not (value.startswith(("https://", "http://")) or value.startswith("/") and not value.startswith("//")):
            raise ValueError("Đường dẫn phải là HTTP, HTTPS hoặc đường dẫn nội bộ.")
        return value


class MovieCreate(MovieFields):
    ma_phim: Id


class MoviePatch(Input):
    ten_phim: MovieName | None = None
    thoi_luong_phut: Duration | None = None
    ngay_bat_dau_duoc_chieu: date | None = None
    ngay_ket_thuc_duoc_chieu: date | None = None
    trang_thai: MovieStatus | None = None
    ngon_ngu_goc: Language | None = None
    tuoi_toi_thieu: Rating | None = None
    tom_tat: str | None = None
    ngay_khoi_chieu: date | None = None
    poster_url: str | None = None
    trailer_url: str | None = None


class ShowWrite(Input):
    ma_phim: Id
    ma_phong: Id
    thoi_diem_bat_dau: AwareDatetime
    thoi_luong_ap_dung: Annotated[int, Field(gt=0, le=2147483632)]
    dinh_dang: Annotated[str, StringConstraints(min_length=1, max_length=30)]
    long_tieng: Language | None = None
    phu_de: list[Language] = Field(default_factory=list, max_length=20)
    trang_thai: ShowStatus


class ProductCount(Input):
    ma_san_pham: Id
    so_luong: Annotated[int, Field(gt=0, le=2147483647, strict=True)]


class OrderCreate(Input):
    ma_suat: Id | None = None
    ma_chi_nhanh: Id | None = None
    ghe: list[SeatId] = Field(default_factory=list, max_length=100)
    san_pham: list[ProductCount] = Field(default_factory=list, max_length=100)
    email: Annotated[str, StringConstraints(max_length=254)] | None = None
    sdt: Annotated[str, StringConstraints(max_length=20)] | None = None

    @field_validator("email", "sdt")
    @classmethod
    def validate_contact(cls, value: str | None, info):
        if not value:
            return None
        pattern = r"[^@\s]+@[^@\s]+\.[^@\s]+" if info.field_name == "email" else r"(?:0|\+84)\d{9}"
        if not re.fullmatch(pattern, value):
            raise ValueError("Thông tin liên hệ không hợp lệ.")
        return value

    @model_validator(mode="after")
    def validate_selection(self):
        if not self.email and not self.sdt:
            raise ValueError("Cần email hoặc số điện thoại.")
        if self.ma_suat and not self.ghe or not self.ma_suat and (self.ghe or not self.ma_chi_nhanh or not self.san_pham):
            raise ValueError("Chọn ghế cho suất hoặc chọn chi nhánh và sản phẩm.")
        if len(set(self.ghe)) != len(self.ghe) or len({p.ma_san_pham for p in self.san_pham}) != len(self.san_pham):
            raise ValueError("Ghế hoặc sản phẩm bị lặp.")
        return self


class PromotionCheck(Input):
    ma_nhap: Annotated[str, StringConstraints(min_length=1, max_length=50)]


class ConfirmOrder(Input):
    ma_nhap: Annotated[str, StringConstraints(min_length=1, max_length=50)] | None = None
    phuong_thuc: Literal["DEMO"]
    idempotency_key: Annotated[str, StringConstraints(min_length=1, max_length=128)]


class AdminLogin(Input):
    password: Annotated[str, StringConstraints(min_length=1, max_length=256)]
