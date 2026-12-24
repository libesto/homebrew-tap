#!/usr/bin/env ruby
# frozen_string_literal: true

require "base64"
require "digest"
require "json"
require "net/http"
require "open-uri"
require "uri"

ROOT = File.expand_path("..", __dir__)

CASKS = [
  {
    path: "Casks/langswitcher.rb",
    repo: "reg2005/langSwitcher",
    version_regex: /version "([^"]+)"/,
    sha_regex: /sha256 "([a-f0-9]{64})"/,
    assets: {
      universal: /^LangSwitcher-(?<version>.+)-universal\.dmg$/,
    },
  },
  {
    path: "Casks/unblock-pro.rb",
    repo: "by-sonic/unblock-pro",
    version_regex: /version "([^"]+)"/,
    sha_regex: /sha256 arm:\s+"([a-f0-9]{64})",\n\s+intel: "([a-f0-9]{64})"/,
    assets: {
      arm: /^UnblockPro-(?<version>.+)-mac-arm64\.zip$/,
      intel: /^UnblockPro-(?<version>.+)-mac-x64\.zip$/,
    },
  },
  {
    path: "Casks/open-tangerine.rb",
    repo: "sintaxerrorpvtltd/Open-Tangerine",
    version_regex: /version "([^"]+)"/,
    sha_regex: /sha256 "([a-f0-9]{64})"/,
    assets: {
      universal: /^Open-Tangerine-(?<version>.+)-macOS\.zip$/,
    },
  },
].freeze

def github_api(path)
  uri = URI("https://api.github.com/#{path}")
  request = Net::HTTP::Get.new(uri)
  request["Accept"] = "application/vnd.github+json"
  request["User-Agent"] = "libesto-homebrew-tap-cask-updater"
  request["Authorization"] = "Bearer #{ENV.fetch("GITHUB_TOKEN")}" if ENV["GITHUB_TOKEN"]

  response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
    http.request(request)
  end

  unless response.is_a?(Net::HTTPSuccess)
    raise "GitHub API request failed for #{path}: #{response.code} #{response.body}"
  end

  response.body
end

def latest_release(repo)
  JSON.parse(github_api("repos/#{repo}/releases/latest"))
end

def latest_gifski_download(repo)
  readme = JSON.parse(github_api("repos/#{repo}/contents/readme.md"))
  readme_content = Base64.decode64(readme.fetch("content")).force_encoding(Encoding::UTF_8)
  raise "README is not valid UTF-8: #{repo}/readme.md" unless readme_content.valid_encoding?

  match = readme_content.match(
    /\*\*Non-App Store version\*\*.*?\[Download\]\((?<url>https:\/\/www\.dropbox\.com\/[^)\s]+)\)\s+\*\((?<version>\d+\.\d+\.\d+)\s+.\s+macOS \d+\+\)\*/m
  )
  raise "Non-App Store download not found in #{repo}/readme.md" unless match

  { version: match[:version], url: match[:url] }
end

def download_sha256(url)
  digest = Digest::SHA256.new
  URI.open(url, "User-Agent" => "libesto-homebrew-tap-cask-updater") do |file|
    loop do
      chunk = file.read(16 * 1024)
      break unless chunk

      digest.update(chunk)
    end
  end
  digest.hexdigest
end

def sha256(asset)
  digest = asset.fetch("digest")
  raise "Unsupported digest format for #{asset.fetch("name")}: #{digest}" unless digest.start_with?("sha256:")

  digest.delete_prefix("sha256:")
end

def find_asset(release, name_regex)
  release.fetch("assets").find { |asset| asset.fetch("name").match?(name_regex) } ||
    raise("Asset matching #{name_regex.inspect} not found in #{release.fetch("html_url")}")
end

def asset_version(asset, name_regex)
  match = asset.fetch("name").match(name_regex)
  raise "Asset #{asset.fetch("name")} did not match #{name_regex.inspect}" unless match

  match[:version]
end

def update_cask(cask)
  release = latest_release(cask.fetch(:repo))
  assets = cask.fetch(:assets).transform_values { |regex| find_asset(release, regex) }
  versions = assets.map { |key, asset| [key, asset_version(asset, cask.fetch(:assets).fetch(key))] }.to_h
  version = versions.values.uniq.tap do |values|
    raise "Mismatched asset versions for #{cask.fetch(:repo)}: #{versions.inspect}" unless values.one?
  end.first

  path = File.join(ROOT, cask.fetch(:path))
  content = File.read(path)
  updated = content.sub(cask.fetch(:version_regex), %(version "#{version}"))

  updated =
    if assets.key?(:universal)
      updated.sub(cask.fetch(:sha_regex), %(sha256 "#{sha256(assets.fetch(:universal))}"))
    else
      updated.sub(
        cask.fetch(:sha_regex),
        %(sha256 arm:   "#{sha256(assets.fetch(:arm))}",\n         intel: "#{sha256(assets.fetch(:intel))}")
      )
    end

  if updated == content
    puts "#{cask.fetch(:path)} already up to date (#{version})"
    return
  end

  File.write(path, updated)
  puts "Updated #{cask.fetch(:path)} to #{version}"
end

def update_gifski_cask(repo)
  download = latest_gifski_download(repo)
  uri = URI(download.fetch(:url))
  raise "Unexpected Gifski download host: #{uri.host}" unless uri.scheme == "https" && uri.host == "www.dropbox.com"

  path = File.join(ROOT, "Casks/gifski.rb")
  content = File.read(path)
  current_version = content.match(/version "([^"]+)"/)&.[](1)
  current_url = content.match(/url "([^"]+)"/)&.[](1)
  current_sha = content.match(/sha256 (?:"([a-f0-9]{64})"|:no_check)/)

  if current_version == download.fetch(:version) && current_url == download.fetch(:url) && current_sha&.[](1)
    puts "Casks/gifski.rb already up to date (#{current_version})"
    return
  end

  checksum = download_sha256(download.fetch(:url))
  updated = content.sub(/version "[^"]+"/, %(version "#{download.fetch(:version)}"))
  updated = updated.sub(/sha256 (?:"[a-f0-9]{64}"|:no_check)/, %(sha256 "#{checksum}"))
  updated = updated.sub(/url "[^"]+"/, %(url "#{download.fetch(:url)}"))
  raise "Failed to update Casks/gifski.rb" if updated == content

  File.write(path, updated)
  puts "Updated Casks/gifski.rb to #{download.fetch(:version)}"
end

CASKS.each { |cask| update_cask(cask) }
update_gifski_cask("sindresorhus/Gifski")
