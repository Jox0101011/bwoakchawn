#!/usr/bin/ruby
require 'digest'
require 'json'
require 'time'

class Bwoak

  attr_reader :index, :timestamp, :data, :previous_hash, :nonce, :hash, :difficulty

  def initialize(index, data, previous_hash)
    @index          = index
    @timestamp      = Time.now.utc.iso8601(6)
    @data           = data
    @previous_hash  = previous_hash
    @difficulty     = 5

    @nonce, @hash   = compute_hash
  end

  def compute_hash()
    nonce = 0
    target ="0" * @difficulty

    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    loop do
      hash = calculate_hash(nonce)

      if hash.start_with?(target)
        elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at

        puts "Nonce   ::   #{nonce}"
        puts "Reward  ::   #{@data}"
        puts "Hash    ::   #{hash}"
        puts "Time    ::   #{elapsed.round(9)}s\n"

        return [nonce, hash]
      end

      nonce += 1
    end
  end

  def calculate_hash(nonce = 0)
    payload = {nonce: nonce, index: @index,
               timestamp: @timestamp, data: @data,
               previous_hash: @previous_hash}

    Digest::SHA256.hexdigest(JSON.generate(payload))
  end

end

class Chawn

  attr_reader :chain

  def initialize
    @chain = [alef_block]
  end

  def alef_block
    Bwoak.new(0, "Alef Bwoak", "0" * 64)
  end

  def latest_block
    @chain.last
  end

  def add_block(data)
    previous = latest_block

    block = Bwoak.new(previous.index+1, data, previous.hash)

    @chain << block
  end

  def is_valid?
    @chain.each_with_index do |block, i|

      expected_hash = block.calculate_hash(block.nonce)

      return false unless block.hash == expected_hash

      target = "0" * block.difficulty
      return false unless block.hash.start_with?(target)

      next if i.zero?

      previous = @chain[i - 1]

      return false unless block.previous_hash == previous.hash
      return false unless block.index == previous.index + 1
    end

    true
  end
end

begin
  bwoakchawn = Chawn.new

  while true do

    bwoakchawn.add_block({amount: rand(1..1300000).to_f / 1000000})

  end

rescue Interrupt
  bwoakchawn.chain.each do |bwoak|
    puts "Timestamp           ::    #{bwoak.timestamp}"
    puts "Index               ::    #{bwoak.index}"
    puts "Data                ::    #{bwoak.data}"
    puts "Hash                ::    #{bwoak.hash}"
    puts "Previous            ::    #{bwoak.previous_hash}"
    puts '-' * 90
  end
  puts  "bwoakchawn é valida :: #{bwoakchawn.is_valid?}"
end
