package com.quickbite.cart;

import java.util.List;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class CartController {
    @GetMapping("/cart")
    public Map<String, Object> cart() {
        return Map.of("items", List.of(), "total", 0);
    }
}
