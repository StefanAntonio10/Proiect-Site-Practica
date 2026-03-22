package org.example.mypracticepal.common;

import java.io.Serializable;

public class UserDto implements Serializable {
    private Long id;
    private String fullName;
    private String email;
    private String password;
    private String role;

    public UserDto() {}

    public UserDto(Long id,String fullName, String email, String password, String role) {
        this.id= id;
        this.fullName = fullName;
        this.email = email;
        this.password = password;
        this.role = role;
    }

    // 1. Necesar pentru UserBean (linia 42)
    public String getFullName() {
        return fullName;
    }

    public Long getId() {return id;}

    // 2. Necesar pentru JSP (${user.name})
    public String getName() {
        return fullName;
    }

    public String getEmail() {
        return email;
    }

    public String getPassword() {
        return password;
    }

    public String getRole() {
        return role;
    }

    // Setteri
    public void setFullName(String fullName) { this.fullName = fullName; }
    public void setEmail(String email) { this.email = email; }
    public void setPassword(String password) { this.password = password; }
    public void setRole(String role) { this.role = role; }
    public void setId(Long id) { this.id = id; }
}