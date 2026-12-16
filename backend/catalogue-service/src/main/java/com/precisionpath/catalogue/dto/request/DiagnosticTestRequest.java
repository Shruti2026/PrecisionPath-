package com.precisionpath.catalogue.dto.request;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public class DiagnosticTestRequest {

    @NotBlank(message = "Test code is required")
    @Size(max = 50)
    private String testCode;

    @NotBlank(message = "Test name is required")
    @Size(max = 150)
    private String name;

    private String description;

    @NotNull(message = "Category ID is required")
    @Positive(message = "Category ID must be positive")
    private Long categoryId;

    @NotNull(message = "Price is required")
    @DecimalMin(value = "0.01", message = "Price must be greater than zero")
    @Digits(integer = 8, fraction = 2)
    private BigDecimal price;

    @Size(max = 100)
    private String sampleType;

    private String preparationInstructions;

    @Positive(message = "Turnaround hours must be positive")
    private Integer estimatedTurnaroundHours;

    @Positive(message = "Duration must be positive")
    private Integer durationMinutes;

    private Boolean fastingRequired = false;

    private Boolean prescriptionRequired = false;

    public DiagnosticTestRequest() {
    }

    public String getTestCode() { return testCode; }
    public void setTestCode(String testCode) { this.testCode = testCode; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Long getCategoryId() { return categoryId; }
    public void setCategoryId(Long categoryId) { this.categoryId = categoryId; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public String getSampleType() { return sampleType; }
    public void setSampleType(String sampleType) { this.sampleType = sampleType; }

    public String getPreparationInstructions() { return preparationInstructions; }
    public void setPreparationInstructions(String preparationInstructions) {
        this.preparationInstructions = preparationInstructions;
    }

    public Integer getEstimatedTurnaroundHours() { return estimatedTurnaroundHours; }
    public void setEstimatedTurnaroundHours(Integer estimatedTurnaroundHours) {
        this.estimatedTurnaroundHours = estimatedTurnaroundHours;
    }

    public Integer getDurationMinutes() { return durationMinutes; }
    public void setDurationMinutes(Integer durationMinutes) {
        this.durationMinutes = durationMinutes;
    }

    public Boolean getFastingRequired() { return fastingRequired; }
    public void setFastingRequired(Boolean fastingRequired) {
        this.fastingRequired = fastingRequired;
    }

    public Boolean getPrescriptionRequired() { return prescriptionRequired; }
    public void setPrescriptionRequired(Boolean prescriptionRequired) {
        this.prescriptionRequired = prescriptionRequired;
    }
}

