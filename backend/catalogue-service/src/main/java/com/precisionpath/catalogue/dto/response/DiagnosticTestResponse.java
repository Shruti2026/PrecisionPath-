package com.precisionpath.catalogue.dto.response;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class DiagnosticTestResponse {

    private Long id;
    private String testCode;
    private String name;
    private String description;

    private Long categoryId;
    private String categoryName;

    private BigDecimal price;
    private String sampleType;
    private String preparationInstructions;
    private Integer estimatedTurnaroundHours;
    private Integer durationMinutes;
    private Boolean fastingRequired;
    private Boolean prescriptionRequired;
    private Boolean active;

    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public DiagnosticTestResponse() {
    }

    public DiagnosticTestResponse(
            Long id,
            String testCode,
            String name,
            String description,
            Long categoryId,
            String categoryName,
            BigDecimal price,
            String sampleType,
            String preparationInstructions,
            Integer estimatedTurnaroundHours,
            Integer durationMinutes,
            Boolean fastingRequired,
            Boolean prescriptionRequired,
            Boolean active,
            LocalDateTime createdAt,
            LocalDateTime updatedAt) {

        this.id = id;
        this.testCode = testCode;
        this.name = name;
        this.description = description;
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.price = price;
        this.sampleType = sampleType;
        this.preparationInstructions = preparationInstructions;
        this.estimatedTurnaroundHours = estimatedTurnaroundHours;
        this.durationMinutes = durationMinutes;
        this.fastingRequired = fastingRequired;
        this.prescriptionRequired = prescriptionRequired;
        this.active = active;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public Long getId() { return id; }
    public String getTestCode() { return testCode; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public Long getCategoryId() { return categoryId; }
    public String getCategoryName() { return categoryName; }
    public BigDecimal getPrice() { return price; }
    public String getSampleType() { return sampleType; }
    public String getPreparationInstructions() { return preparationInstructions; }
    public Integer getEstimatedTurnaroundHours() { return estimatedTurnaroundHours; }
    public Integer getDurationMinutes() { return durationMinutes; }
    public Boolean getFastingRequired() { return fastingRequired; }
    public Boolean getPrescriptionRequired() { return prescriptionRequired; }
    public Boolean getActive() { return active; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public LocalDateTime getUpdatedAt() { return updatedAt; }
}

