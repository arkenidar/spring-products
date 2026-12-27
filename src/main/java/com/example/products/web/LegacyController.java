package com.example.products.web;

import com.example.products.model.Product;
import com.example.products.repository.ProductRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * Backward-compatible endpoints preserving the original public URLs
 * (e.g. https://arkenidar.com/spring/list).
 */
@RestController
public class LegacyController {

    private final ProductRepository productRepository;

    public LegacyController(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    @GetMapping("/list")
    public List<Product> list() {
        return productRepository.findAll();
    }
}
