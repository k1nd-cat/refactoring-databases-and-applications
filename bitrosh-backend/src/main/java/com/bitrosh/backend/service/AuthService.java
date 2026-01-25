package com.bitrosh.backend.service;

import com.bitrosh.backend.cofiguration.DtoMapper;
import com.bitrosh.backend.dao.entity.RefreshToken;
import com.bitrosh.backend.dao.entity.User;
import com.bitrosh.backend.dao.entity.UserWorkspace;
import com.bitrosh.backend.dao.entity.Workspace;
import com.bitrosh.backend.dao.repository.RefreshTokenRepository;
import com.bitrosh.backend.dao.repository.RoleRepository;
import com.bitrosh.backend.dao.repository.UserWorkspaceRepository;
import com.bitrosh.backend.dao.repository.WorkspaceRepository;
import com.bitrosh.backend.dto.auth.CreateUserRequest;
import com.bitrosh.backend.dto.auth.JwtAuthDto;
import com.bitrosh.backend.dto.auth.RefreshTokenRequest;
import com.bitrosh.backend.dto.auth.SignInRequest;
import com.bitrosh.backend.dto.auth.SignUpRequest;
import com.bitrosh.backend.dto.core.UserInfoDto;
import com.bitrosh.backend.dto.core.WorkspaceResDto;
import com.bitrosh.backend.dto.core.WorkspaceOrChatRoleDto;
import com.bitrosh.backend.dto.types.StringDto;
import com.bitrosh.backend.exception.EntityNotFoundException;
import com.bitrosh.backend.exception.IncorrectLoginDataException;
import com.bitrosh.backend.exception.NoRulesException;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserService userService;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final DtoMapper dtoMapper;
    private final RefreshTokenRepository refreshTokenRepository;
    private final WorkspaceRepository workspaceRepository;
    private final UserWorkspaceRepository userWorkspaceRepository;
    private final RoleRepository roleRepository;

    @PostConstruct
    public void init() {
        if (userService.getAdminCount() == 0) {
            userService.create(User.builder().username("admin")
                    .password(passwordEncoder.encode("admin"))
                    .role(User.Role.ADMIN)
                    .build());
        }
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public JwtAuthDto signUp(SignUpRequest request) {

        User user = User.builder()
                .username(request.getUsername())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(User.Role.USER)
                .build();

        userService.create(user);

        // Create or get "default" workspace and add user to it
        Workspace defaultWorkspace;
        boolean isFirstUser = !workspaceRepository.existsByName("default");
        
        if (isFirstUser) {
            // Create "default" workspace for the first user
            defaultWorkspace = Workspace.builder()
                    .name("default")
                    .title("Рабочее пространство по умолчанию")
                    .createdAt(LocalDateTime.now())
                    .build();
            defaultWorkspace = workspaceRepository.save(defaultWorkspace);
            
            // Add user as ADMIN to the default workspace
            userWorkspaceRepository.save(
                    UserWorkspace.builder()
                            .workspace(defaultWorkspace)
                            .user(user)
                            .role(roleRepository.findByName(WorkspaceOrChatRoleDto.ADMIN.name())
                                    .orElseThrow(() -> new EntityNotFoundException("Роль ADMIN не найдена")))
                            .build());
        } else {
            // Get existing "default" workspace
            defaultWorkspace = workspaceRepository.findById("default")
                    .orElseThrow(() -> new EntityNotFoundException("Рабочее пространство 'default' не найдено"));
            
            // Add user as USER_RW to the default workspace
            userWorkspaceRepository.save(
                    UserWorkspace.builder()
                            .workspace(defaultWorkspace)
                            .user(user)
                            .role(roleRepository.findByName(WorkspaceOrChatRoleDto.USER_RW.name())
                                    .orElseThrow(() -> new EntityNotFoundException("Роль USER_RW не найдена")))
                            .build());
        }

        String accessToken = jwtService.generateAccessToken(user);
        String refreshToken = jwtService.generateRefreshToken(user);
        
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime expiresAt = now.plusDays(7);
        
        refreshTokenRepository.save(RefreshToken.builder()
                .user(user)
                .token(refreshToken)
                .expiresAt(expiresAt)
                .createdAt(now)
                .build());

        return JwtAuthDto.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .userId(user.getId())
                .username(request.getUsername())
                .role(user.getRole().name())
                .currentWorkspace(dtoMapper.map(user.getCurrentWorkspace(), WorkspaceResDto.class))
                .build();
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public JwtAuthDto signIn(SignInRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.getUsername(),
                            request.getPassword())
            );
        } catch (AuthenticationException e) {
            throw new IncorrectLoginDataException("Неверный логин или пароль");
        }

        User user = (User) userService
                .userDetailsService()
                .loadUserByUsername(request.getUsername());

        String accessToken = jwtService.generateAccessToken(user);
        String refreshToken = jwtService.generateRefreshToken(user);
        
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime expiresAt = now.plusDays(7);
        
        refreshTokenRepository.save(RefreshToken.builder()
                .user(user)
                .token(refreshToken)
                .expiresAt(expiresAt)
                .createdAt(now)
                .build());

        return JwtAuthDto.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .userId(user.getId())
                .username(request.getUsername())
                .role(user.getRole().name())
                .currentWorkspace(dtoMapper.map(user.getCurrentWorkspace(), WorkspaceResDto.class))
                .build();
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public JwtAuthDto refreshToken(RefreshTokenRequest request) {
        RefreshToken refreshToken = refreshTokenRepository.findByToken(request.getRefreshToken())
                .orElseThrow(() -> new EntityNotFoundException("Refresh токен не найден"));

        if (refreshToken.getExpiresAt().isBefore(LocalDateTime.now())) {
            refreshTokenRepository.delete(refreshToken);
            throw new IncorrectLoginDataException("Refresh токен истек");
        }

        User user = refreshToken.getUser();
        String newAccessToken = jwtService.generateAccessToken(user);

        return JwtAuthDto.builder()
                .accessToken(newAccessToken)
                .refreshToken(refreshToken.getToken())
                .userId(user.getId())
                .username(user.getUsername())
                .role(user.getRole().name())
                .currentWorkspace(dtoMapper.map(user.getCurrentWorkspace(), WorkspaceResDto.class))
                .build();
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public UserInfoDto createByRequest(User user, CreateUserRequest request) {
        if (!user.isAdmin()) {
            throw new NoRulesException("У пользователя нет прав для создания пользователей");
        }

        User newUser = User.builder()
                .username(request.getUsername())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(User.Role.valueOf(String.valueOf(request.getRole())))
                .build();

        return dtoMapper.map(userService.create(newUser), UserInfoDto.class);
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void changePassword(User user, StringDto newPassword) {
        user.setPassword(passwordEncoder.encode(newPassword.getValue()));
        userService.save(user);
    }
}
