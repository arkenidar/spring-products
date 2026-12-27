package com.example.products.repository;

import com.example.products.model.Product;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.embedded.EmbeddedDatabase;
import org.springframework.jdbc.datasource.embedded.EmbeddedDatabaseBuilder;
import org.springframework.jdbc.datasource.embedded.EmbeddedDatabaseType;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class ProductRepositoryTest {

    private EmbeddedDatabase db;
    private ProductRepository productRepository;

    @BeforeEach
    void setUp() {
        db = new EmbeddedDatabaseBuilder()
                .setType(EmbeddedDatabaseType.H2)
                .addScript("classpath:schema.sql")
                .build();
        productRepository = new ProductRepository(new JdbcTemplate(db));
    }

    @AfterEach
    void tearDown() {
        db.shutdown();
    }

    @Test
    void saveAndFindAll() {
        Product saved = productRepository.save("Widget", "A cool widget", 10L, 1000L);

        assertThat(saved.id()).isNotNull();

        List<Product> products = productRepository.findAll();
        assertThat(products).hasSize(1);
        assertThat(products.get(0).name()).isEqualTo("Widget");
        assertThat(products.get(0).availability()).isEqualTo(10L);
        assertThat(products.get(0).price()).isEqualTo(1000L);
    }

    @Test
    void findByIdReturnsPresentOrEmpty() {
        Product saved = productRepository.save("Gadget", "A gadget", 5L, 500L);

        assertThat(productRepository.findById(saved.id())).contains(saved);
        assertThat(productRepository.findById(999L)).isEmpty();
    }
}
