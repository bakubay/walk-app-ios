//
//  OnboardingView.swift
//  walk
//
//  Created by mac on 31.08.2025.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack {
            TabView {
                OnboardingPageView(
                    imageName: "figure.walk.circle.fill",
                    title: "Interval Training Made Simple",
                    description: "Alternate between fast and slow walking to build endurance and burn more calories."
                )

                OnboardingPageView(
                    imageName: "timer",
                    title: "Stay Focused",
                    description: "Built-in timer keeps you on track. Live Activities show progress on your lock screen."
                )

                OnboardingPageView(
                    imageName: "chart.bar.xaxis",
                    title: "Track Your Progress",
                    description: "Monitor your streaks and workout history to stay motivated and see improvement."
                )
            }
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))

            Button(action: {
                dismiss()
            }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.buttonPrimary)
                    .cornerRadius(12)
            }
            .padding()
        }
    }
}

struct OnboardingPageView: View {
    let imageName: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(Theme.primary)

            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Theme.textPrimary)

            Text(description)
                .font(.body)
                .foregroundColor(Theme.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
}
