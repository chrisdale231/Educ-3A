type Payload = Record<string, unknown>;

const labels: Record<string, string> = {
  object: 'Selected object', mass_g: 'Mass (g)', volume_cm3: 'Volume (cm³)',
  density_g_cm3: 'Density (g/cm³)', initial_ml: 'Initial water (mL)',
  final_ml: 'Final water (mL)', completed_steps: 'Lab steps completed',
  completed_levels: 'Game levels completed', correct_count: 'Correct answers',
  incorrect_count: 'Incorrect answers', percentage: 'Accuracy (%)',
  experiment: 'Experiment', fluid: 'Fluid', fluid_density_g_cm3: 'Fluid density (g/cm³)',
  prediction: 'Prediction', observed: 'Observed', prediction_correct: 'Prediction correct',
  completion_status: 'Completion status',
};

function display(value: unknown): string {
  if (typeof value === 'boolean') return value ? 'Yes' : 'No';
  if (typeof value === 'string' || typeof value === 'number') return String(value);
  return JSON.stringify(value);
}

/** Only expose facts present in a synced event; never infer missing answers. */
export function evidenceLines(payload: Payload): string[] {
  const observation = payload.observation;
  const facts = observation && typeof observation === 'object' && !Array.isArray(observation)
    ? observation as Payload : payload;
  const lines = Object.entries(labels).flatMap(([key, label]) =>
    facts[key] == null ? [] : [`${label}: ${display(facts[key])}`]);
  const fluidTests = facts.fluid_tests;
  if (Array.isArray(fluidTests)) fluidTests.forEach((test, index) => {
    if (test && typeof test === 'object') {
      const row = test as Payload;
      lines.push(`Fluid test ${index + 1}: ${display(row.fluid ?? row.fluid_id ?? '')} — prediction ${display(row.prediction ?? 'not recorded')}, observed ${display(row.observed ?? 'not recorded')}`);
    }
  });
  const questions = facts.questions ?? payload.answers;
  if (Array.isArray(questions)) questions.forEach((answer, index) => {
    if (!answer || typeof answer !== 'object') return;
    const row = answer as Payload;
    const chosen = row.answer_id ?? row.original_submitted_answer ?? row.selected_answer_index;
    const correct = row.correct_answer_id ?? row.correct_answer_index;
    const correctness = row.correct === true || row.is_correct === true ? 'correct' :
      row.correct === false || row.is_correct === false ? 'incorrect' : 'not recorded';
    lines.push(`Question ${row.question_number ?? row.question_index ?? index + 1}: selected ${display(chosen ?? 'not recorded')}; correct ${display(correct ?? 'not recorded')}; ${correctness}`);
  });
  if (Array.isArray(facts.practice_attempts))
    lines.push(`Practice attempts: ${facts.practice_attempts.length} (excluded from graded score)`);
  return lines;
}
