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
                    title: "Welcome to Walk!",
                    description: "The simplest way to elevate your fitness with interval training."
                )
                
                OnboardingPageView(
                    imageName: "timer",
                    title: "Stay on Track",
                    description: "Our easy-to-use timer keeps you focused on your workout, not on your phone."
                )
                
                OnboardingPageView(
                    imageName: "chart.bar.xaxis",
                    title: "Watch Your Progress",
                    description: "Track your streaks and history to stay motivated and see how far you've come."
                )
                
                OnboardingPageView(
                    imageName: "iphone.gen3",
                    title: "Glance and Go",
                    description: "Keep your momentum with Live Activities on your Lock Screen and Dynamic Island."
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
                    .background(Theme.Button.primary)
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
                .foregroundColor(Theme.sapphireBlue)

            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Theme.primaryText)

            Text(description)
                .font(.body)
                .foregroundColor(Theme.champagneGold)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    OnboardingView()
}
