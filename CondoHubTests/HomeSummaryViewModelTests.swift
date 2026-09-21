//
//  HomeSummaryViewModelTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub
import Combine

@MainActor
struct HomeSummaryViewModelTests {
    
    @Test func testInitialState() async throws {
        // Given
        let mockPaymentRepository = MockPaymentRepository()
        let mockMaintenanceRepository = MockMaintenanceRepository()
        let mockHomeUseCase = HomeUseCase()
        let mockAuthService = MockAuthService(isAuthenticated: true)
        
        // When
        let viewModel = HomeSummaryViewModel(
            paymentRepository: mockPaymentRepository,
            maintenanceRepository: mockMaintenanceRepository,
            homeUseCase: mockHomeUseCase,
            authService: mockAuthService
        )
        
        // Then
        #expect(viewModel.greetingText.isEmpty == false)
        #expect(viewModel.outstandingBalance == 0.0)
        #expect(viewModel.activeMaintenanceCount == 0)
    }
    
    @Test func testLoadSummaryData() async throws {
        // Given
        let mockPaymentRepository = MockPaymentRepository()
        let mockMaintenanceRepository = MockMaintenanceRepository()
        let mockHomeUseCase = HomeUseCase()
        let mockAuthService = MockAuthService(isAuthenticated: true)
        
        let viewModel = HomeSummaryViewModel(
            paymentRepository: mockPaymentRepository,
            maintenanceRepository: mockMaintenanceRepository,
            homeUseCase: mockHomeUseCase,
            authService: mockAuthService
        )
        
        // When
        await viewModel.loadSummaryData()
        
        // Then
        #expect(!viewModel.greetingText.isEmpty)
        #expect(viewModel.outstandingBalance >= 0.0)
        #expect(viewModel.activeMaintenanceCount >= 0)
    }
    
    @Test func testGreetingTextGeneration() async throws {
        // Given
        let mockPaymentRepository = MockPaymentRepository()
        let mockMaintenanceRepository = MockMaintenanceRepository()
        let mockHomeUseCase = HomeUseCase()
        let mockAuthService = MockAuthService(isAuthenticated: true)
        
        let viewModel = HomeSummaryViewModel(
            paymentRepository: mockPaymentRepository,
            maintenanceRepository: mockMaintenanceRepository,
            homeUseCase: mockHomeUseCase,
            authService: mockAuthService
        )
        
        // When
        await viewModel.loadSummaryData()
        
        // Then
        #expect(!viewModel.greetingText.isEmpty)
    }
}