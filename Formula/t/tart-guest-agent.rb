# typed: false
# frozen_string_literal: true

class TartGuestAgent < Formula
  desc "Guest agent for Tart VMs"
  homepage "https://github.com/openai/tart-guest-agent"
  license "FSL-1.1-ALv2"

  if OS.mac?
    url "https://github.com/openai/tart-guest-agent/releases/download/v0.16.0/tart-guest-agent-darwin-all.tar.gz"
    sha256 "eba1075696c9ef92fd9da6a7d66e2fcaf999f12ea313d83630dea994cfbc459d"
  end

  if OS.linux? && Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
    url "https://github.com/openai/tart-guest-agent/releases/download/v0.16.0/tart-guest-agent-linux-amd64.tar.gz"
    sha256 "5aa2de363509edc7282fd35b323c36a78cd75fd660603749dcf570bf59f290bd"
  end

  if OS.linux? && Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
    url "https://github.com/openai/tart-guest-agent/releases/download/v0.16.0/tart-guest-agent-linux-arm64.tar.gz"
    sha256 "f056bcb6dd849d1b9e80363dd30b3725025d91bdb9876b3d8ef3b6b6ea01ab70"
  end

  def install
    bin.install "tart-guest-agent"
  end

  test do
    system bin/"tart-guest-agent", "--version"
  end
end
