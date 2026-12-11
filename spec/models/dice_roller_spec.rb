require "rails_helper"

describe DiceRoller do
  it "grades a percentile check the way the rules do" do
    expect(DiceRoller.outcome_for(1, 60)).to eq("critical")
    expect(DiceRoller.outcome_for(12, 60)).to eq("extreme")
    expect(DiceRoller.outcome_for(30, 60)).to eq("hard")
    expect(DiceRoller.outcome_for(60, 60)).to eq("regular")
    expect(DiceRoller.outcome_for(61, 60)).to eq("failure")
    expect(DiceRoller.outcome_for(96, 40)).to eq("fumble")
    expect(DiceRoller.outcome_for(100, 90)).to eq("fumble")
  end

  it "rolls an expression with a modifier" do
    result = DiceRoller.new(random: Random.new(1)).roll(".r 3d6+2")

    expect(result.total).to be_between(5, 20)
    expect(result.summary).to start_with("rolls 3d6+2:")
  end

  it "explains a command it can't read" do
    expect { DiceRoller.new.roll(".rc Spot Hidden") }.to raise_error(DiceRoller::Error, /target value/)
  end
end
