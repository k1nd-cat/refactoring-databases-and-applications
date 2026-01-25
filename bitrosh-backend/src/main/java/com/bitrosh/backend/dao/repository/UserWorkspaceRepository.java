package com.bitrosh.backend.dao.repository;

import com.bitrosh.backend.dao.entity.UserWorkspace;
import com.bitrosh.backend.dao.entity.ids.UserWorkspaceId;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserWorkspaceRepository extends JpaRepository<UserWorkspace, UserWorkspaceId> {
    boolean existsByUserIdAndWorkspaceName(Long userId, String workspaceName);
    boolean existsByUserIdAndWorkspaceNameAndRoleName(Long userId, String workspaceName, String roleName);
    Page<UserWorkspace> findByWorkspaceName(String workspaceName, Pageable pageable);
    
    @Query("select uw from UserWorkspace uw where uw.workspace.name = :workspaceName and uw.user.username = :username")
    Optional<UserWorkspace> findByWorkspaceNameAndUsername(@Param("workspaceName") String workspaceName, @Param("username") String username);
}
