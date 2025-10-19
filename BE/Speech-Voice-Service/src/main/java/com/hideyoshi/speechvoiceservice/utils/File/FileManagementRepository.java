package com.hideyoshi.speechvoiceservice.utils.File;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FileManagementRepository extends JpaRepository<FileManagement,String> {


    FileManagement findByName(String name);
}
