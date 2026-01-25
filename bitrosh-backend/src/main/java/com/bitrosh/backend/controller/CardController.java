package com.bitrosh.backend.controller;

import java.util.List;

import com.bitrosh.backend.dao.entity.User;
import com.bitrosh.backend.dto.core.CardReqDto;
import com.bitrosh.backend.dto.core.CardResDto;
import com.bitrosh.backend.service.CardService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1")
@Tag(name = "Работа с канбан доской")
public class CardController {

    private final CardService cardService;

    @Operation(summary = "Получить список карточек по колонке")
    @GetMapping("/board-columns/{id}/cards")
    public List<CardResDto> getCardsByColumn(
            @AuthenticationPrincipal User user,
            @PathVariable("id") Long boardColumnId
    ) {
        return cardService.getCardsByBoardColumn(user, boardColumnId);
    }

    @Operation(summary = "Получить список карточек по рабочему пространству")
    @GetMapping("/workspaces/{name}/cards")
    public List<CardResDto> getCardsByWorkspace(
            @AuthenticationPrincipal User user,
            @PathVariable("name") String workspaceName
    ) {
        return cardService.getCardsByWorkspace(user, workspaceName);
    }

    @Operation(summary = "Получить карточку по id")
    @GetMapping("/cards/{id}")
    public CardResDto getCard(
            @AuthenticationPrincipal User user,
            @PathVariable("id") Long id
    ) {
        return cardService.getCard(user, id);
    }

    @Operation(summary = "Создать карточку")
    @PostMapping("/cards")
    public CardResDto createCard(
            @AuthenticationPrincipal User user,
            @RequestBody CardReqDto cardReqDto
    ) {
        return cardService.createCard(user, cardReqDto);
    }

    @Operation(summary = "Обновить карточку")
    @PutMapping("/cards/{id}")
    public CardResDto updateCard(
            @AuthenticationPrincipal User user,
            @PathVariable("id") Long id,
            @RequestBody CardReqDto cardReqDto
    ) {
        return cardService.updateCard(user, id, cardReqDto);
    }

    @Operation(summary = "Удалить карточку")
    @DeleteMapping("/cards/{id}")
    public void deleteCard(
            @AuthenticationPrincipal User user,
            @PathVariable("id") Long id
    ) {
        cardService.deleteCard(user, id);
    }
}
