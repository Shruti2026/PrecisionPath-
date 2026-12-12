$services = @(
    @{ Name = "catalogue"; Artifact = "catalogue-service"; Port = 8082 },
    @{ Name = "booking"; Artifact = "booking-service"; Port = 8083 },
    @{ Name = "payment"; Artifact = "payment-service"; Port = 8084 },
    @{ Name = "appointment"; Artifact = "appointment-service"; Port = 8085 },
    @{ Name = "queue"; Artifact = "queue-service"; Port = 8086 },
    @{ Name = "notification"; Artifact = "notification-service"; Port = 8087 },
    @{ Name = "laboperations"; Artifact = "lab-operations-service"; Port = 8088 },
    @{ Name = "report"; Artifact = "report-service"; Port = 8089 }
)

$pomTemplate = @'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.2.0</version>
        <relativePath/>
    </parent>

    <groupId>com.precisionpath</groupId>
    <artifactId>@ARTIFACT@</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>@ARTIFACT@</name>

    <properties>
        <java.version>21</java.version>
        <spring-cloud.version>2026.0.0</spring-cloud.version>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
'@

$yamlTemplate = @'
server:
  port: @PORT@

spring:
  application:
    name: @ARTIFACT@

eureka:
  client:
    register-with-eureka: true
    fetch-registry: true
    service-url:
      defaultZone: http://localhost:8761/eureka/
  instance:
    prefer-ip-address: true

management:
  endpoints:
    web:
      exposure:
        include: health,info
'@

$javaTemplate = @'
package com.precisionpath.@PACKAGE@;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class @CLASS@Application {

    public static void main(String[] args) {
        SpringApplication.run(@CLASS@Application.class, args);
    }
}
'@

foreach ($service in $services) {
    $name = $service.Name
    $artifact = $service.Artifact
    $port = $service.Port
    $packagePath = "com.precisionpath.$name"
    $className = (Get-Culture).TextInfo.ToTitleCase($name)

    $base = "backend\$artifact"
    $javaDir = "$base\src\main\java\com\precisionpath\$name"
    $resourcesDir = "$base\src\main\resources"

    New-Item -ItemType Directory -Force -Path $javaDir, $resourcesDir | Out-Null

    $pom = $pomTemplate.Replace("@ARTIFACT@", $artifact)
    $yaml = $yamlTemplate.Replace("@PORT@", "$port").Replace("@ARTIFACT@", $artifact)
    $java = $javaTemplate.Replace("@PACKAGE@", $name).Replace("@CLASS@", $className)

    if (-not (Test-Path "$base\pom.xml")) {
        Set-Content -Path "$base\pom.xml" -Value $pom -Encoding UTF8
    }

    if (-not (Test-Path "$resourcesDir\application.yaml")) {
        Set-Content -Path "$resourcesDir\application.yaml" -Value $yaml -Encoding UTF8
    }

    $javaFile = "$javaDir\${className}Application.java"
    if (-not (Test-Path $javaFile)) {
        Set-Content -Path $javaFile -Value $java -Encoding UTF8
    }

    Write-Host "Created/checked $artifact on port $port"
}
