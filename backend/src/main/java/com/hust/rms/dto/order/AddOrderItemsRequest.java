package com.hust.rms.dto.order;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import java.util.List;

public record AddOrderItemsRequest(
        @NotEmpty(message = "Danh sách món gọi không được để trống")
        List<@NotNull(message = "Dòng món không được null") @Valid OrderItemRequest> items
) {
}
