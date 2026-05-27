//
//  SearchView.swift
//  FeatureSearch
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI
import DesignSystem
import Core

/// 도시 검색 화면.
/// Composition Root에서 ViewModel이 주입된다.
public struct SearchView: View {

    @Bindable private var viewModel: SearchViewModel

    public init(viewModel: SearchViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            WeatherColors.background
                .ignoresSafeArea()

            VStack(spacing: 24) {
                titleSection
                searchFieldSection
                searchButtonSection
                statusSection
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 60)
        }
    }

    // MARK: - Sections

    private var titleSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 60))
                .foregroundStyle(.yellow, .white)

            Text("날씨 검색")
                .font(WeatherTypography.cityName)
                .foregroundStyle(WeatherColors.primary)
        }
    }

    private var searchFieldSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(WeatherColors.secondary)

            TextField("도시명을 입력하세요 (예: Seoul)", text: $viewModel.query)
                .foregroundStyle(WeatherColors.primary)
                .autocorrectionDisabled()
                .onSubmit {
                    Task { await viewModel.search() }
                }
        }
        .padding(14)
        .background(WeatherColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var searchButtonSection: some View {
        Button {
            Task { await viewModel.search() }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("검색")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(14)
            .background(Color.blue)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(viewModel.isLoading || !viewModel.query.isValidCityQuery)
    }

    @ViewBuilder
    private var statusSection: some View {
        if let error = viewModel.errorMessage {
            ErrorView(message: error) {
                Task { await viewModel.search() }
            }
        } else if let city = viewModel.selectedCity {
            VStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.green)
                Text("'\(city)' 날씨 불러오기 성공")
                    .font(WeatherTypography.description)
                    .foregroundStyle(WeatherColors.primary)
            }
        }
    }
}
