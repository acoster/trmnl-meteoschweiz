# frozen_string_literal: true

require 'json'

# Run with `trmnlp test` (add `--report report` for a page of every screen it drew).
RSpec.describe 'MeteoSwiss' do
  fixture = JSON.parse(File.read(File.join(__dir__, 'fixtures/zurich.json')))

  let(:mocks) { { 'https://app-prod-ws.meteoswiss-app.ch/*' => { json: fixture } } }
  let(:custom_fields) { { 'postal_code' => '8001', 'location_name' => 'Zürich', 'language' => 'de' } }

  it_behaves_like 'a publishable recipe'

  describe 'warnings' do
    # Level 2 keeps the black label; 3 is orange and 4–5 red on colour screens.
    { 2 => 'Stufe 2', 3 => 'Stufe 3', 4 => 'Stufe 4', 5 => 'Stufe 5' }.each do |level, text|
      context "when a level #{level} warning is active" do
        let(:mocks) do
          data = fixture.merge('warningsOverview' => [{ 'warnType' => 0, 'warnLevel' => level }])
          { 'https://app-prod-ws.meteoswiss-app.ch/*' => { json: data } }
        end

        %w[full half_horizontal half_vertical].each do |view|
          it "draws the #{view} view" do
            expect(trmnl.render(view:, device: 'og_png', mocks:, custom_fields:))
              .to have_no_problems.and(have_no_overlapping_text).and(have_no_cut_text).and(have_text(text))
          end
        end
      end
    end
  end

  describe 'cursed mode' do
    scenarios = %w[frogs brimstone eternal-night stars-aligned meteors lake cthulhu]
    slot_ms = 600_000

    # Same hash as src/shared.liquid: which scenario an observation time draws.
    scenario_of = ->(time) { (time / slot_ms * 2_654_435_761 % 2**32) / 65_536 % 7 }

    # The first observation from the fixture's onwards that draws each scenario.
    times = scenarios.each_index.to_h do |i|
      slot = (fixture['currentWeather']['time'] / slot_ms..).find { scenario_of.(it * slot_ms) == i }
      [i, slot * slot_ms]
    end

    def draw_cleanly
      have_no_problems.and(have_no_leaked_text).and(have_ink)
                      .and(have_no_overlapping_text).and(have_no_cut_text)
    end

    scenarios.each_with_index do |name, i|
      context "when the #{name} scenario is drawn" do
        let(:mocks) do
          data = fixture.merge('currentWeather' => fixture['currentWeather'].merge('time' => times[i]))
          { 'https://app-prod-ws.meteoswiss-app.ch/*' => { json: data } }
        end

        %w[de fr it en].each do |language|
          it "draws the full view in #{language}" do
            fields = custom_fields.merge('cursed_mode' => '1', 'language' => language)
            expect(trmnl.render(view: 'full', device: 'og_png', mocks:, custom_fields: fields))
              .to draw_cleanly.and(have_text('MeteoAbyss'))
          end
        end

        %w[half_horizontal half_vertical quadrant].each do |view|
          it "draws the #{view} view" do
            fields = custom_fields.merge('cursed_mode' => '1', 'language' => 'fr')
            expect(trmnl.render(view:, device: 'og_png', mocks:, custom_fields: fields)).to draw_cleanly
          end
        end
      end
    end

    it 'leaves the forecast alone when off' do
      expect(trmnl.render(view: 'full', device: 'og_png', mocks:, custom_fields: custom_fields.merge('cursed_mode' => 'off')))
        .not_to have_text('MeteoAbyss')
    end
  end
end
