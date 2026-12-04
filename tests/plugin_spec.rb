# frozen_string_literal: true

require 'json'

# Run with `trmnlp test` (add `--report report` for a page of every screen it drew).
RSpec.describe 'MeteoSwiss' do
  let(:mocks) do
    { 'https://app-prod-ws.meteoswiss-app.ch/*' => { json: JSON.parse(File.read(File.join(__dir__, 'fixtures/zurich.json'))) } }
  end
  let(:custom_fields) { { 'postal_code' => '8001', 'location_name' => 'Zürich', 'language' => 'de' } }

  it_behaves_like 'a publishable recipe'
end
