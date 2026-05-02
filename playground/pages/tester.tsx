import React, { useState, useEffect, useCallback } from 'react'
import Editor from '@monaco-editor/react'
import { Panel, PanelGroup, PanelResizeHandle } from 'react-resizable-panels'
import satori from 'satori'
import toast, { Toaster } from 'react-hot-toast'

interface FontOptions {
  data: Buffer | ArrayBuffer
  name: string
  weight?: 100 | 200 | 300 | 400 | 500 | 600 | 700 | 800 | 900
  style?: 'normal' | 'italic'
  lang?: string
}

type Mode = 'playground' | 'tester'
type TesterFunction = 'satori' | 'stringLength'

const DEFAULT_JSX = `<div
  style={{
    height: '100%',
    width: '100%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: '#f0f0f0',
    fontSize: 24,
  }}
>
  Hello, Satori!
</div>`

async function loadFonts(): Promise<FontOptions[]> {
  if (typeof window === 'undefined') return []

  return [
    {
      name: 'Inter',
      data: await fetch('/inter-latin-ext-400-normal.woff').then((res) =>
        res.arrayBuffer()
      ),
      weight: 400,
      style: 'normal',
    },
    {
      name: 'Inter',
      data: await fetch('/inter-latin-ext-700-normal.woff').then((res) =>
        res.arrayBuffer()
      ),
      weight: 700,
      style: 'normal',
    },
  ]
}

function PlaygroundMode() {
  const [code, setCode] = useState(DEFAULT_JSX)
  const [width, setWidth] = useState(400)
  const [height, setHeight] = useState(200)
  const [result, setResult] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [loading, setLoading] = useState(false)
  const [fonts, setFonts] = useState<FontOptions[]>([])

  useEffect(() => {
    loadFonts().then(setFonts)
  }, [])

  const handleRender = useCallback(async () => {
    setLoading(true)
    setError(null)
    try {
      const element = eval(code)
      const svg = await satori(element, {
        width,
        height,
        fonts,
      })
      setResult(svg)
    } catch (e: any) {
      setError(e.message)
      setResult('')
    } finally {
      setLoading(false)
    }
  }, [code, width, height, fonts])

  useEffect(() => {
    if (fonts.length > 0) {
      handleRender()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [fonts])

  const handleExport = () => {
    if (!result) return
    const blob = new Blob([result], { type: 'image/svg+xml' })
    const url = URL.createObjectURL(blob)
    const a = window.document.createElement('a')
    a.href = url
    a.download = 'satori-output.svg'
    a.click()
    URL.revokeObjectURL(url)
    toast.success('SVG exported!')
  }

  return (
    <PanelGroup direction='horizontal'>
      <Panel defaultSize={50} minSize={30}>
        <div className='editor-panel'>
          <div className='editor-header'>
            <span>JSX Code</span>
            <button onClick={handleRender} disabled={loading}>
              {loading ? 'Rendering...' : 'Render'}
            </button>
          </div>
          <div className='monaco-container'>
            <Editor
              height='100%'
              defaultLanguage='javascript'
              value={code}
              onChange={(val) => setCode(val || '')}
              theme='vs-light'
              options={{
                minimap: { enabled: false },
                fontSize: 14,
                wordWrap: 'on',
              }}
            />
          </div>
        </div>
      </Panel>
      <PanelResizeHandle />
      <Panel defaultSize={50} minSize={30}>
        <div className='preview-panel'>
          <div className='preview-header'>
            <span>
              Preview ({width}x{height})
            </span>
            <button onClick={handleExport} disabled={!result}>
              Export SVG
            </button>
          </div>
          <div className='preview-controls'>
            <label>
              Width:
              <input
                type='number'
                value={width}
                onChange={(e) => setWidth(Number(e.target.value))}
                min={100}
                max={1200}
              />
            </label>
            <label>
              Height:
              <input
                type='number'
                value={height}
                onChange={(e) => setHeight(Number(e.target.value))}
                min={100}
                max={1200}
              />
            </label>
          </div>
          <div className='preview-content'>
            {error ? (
              <div className='error-box'>
                <strong>Error:</strong>
                <pre>{error}</pre>
              </div>
            ) : result ? (
              <div
                className='svg-preview'
                dangerouslySetInnerHTML={{ __html: result }}
              />
            ) : (
              <div className='loading'>Rendering...</div>
            )}
          </div>
        </div>
      </Panel>
    </PanelGroup>
  )
}

interface TestCase {
  name: string
  input: string
  expected?: string
  enabled: boolean
}

function TesterMode() {
  const [selectedFunction, setSelectedFunction] =
    useState<TesterFunction>('satori')
  const [testCases, setTestCases] = useState<TestCase[]>([
    { name: 'Test 1', input: 'Hello, World!', expected: '', enabled: true },
  ])
  const [results, setResults] = useState<{
    [key: string]: { output: any; time: number; error?: string }
  }>({})

  const runTests = useCallback(async () => {
    const newResults: typeof results = {}

    for (const tc of testCases) {
      if (!tc.enabled) continue

      const start = performance.now()
      try {
        let output: any
        if (selectedFunction === 'satori') {
          const element = eval(tc.input)
          output = await satori(element, {
            width: 400,
            height: 200,
            fonts: [],
          })
        } else if (selectedFunction === 'stringLength') {
          // Simple utility function to test
          output = {
            length: tc.input.length,
            uppercase: tc.input.toUpperCase(),
          }
        }
        newResults[tc.name] = {
          output,
          time: performance.now() - start,
        }
      } catch (e: any) {
        newResults[tc.name] = {
          output: null,
          time: performance.now() - start,
          error: e.message,
        }
      }
    }

    setResults(newResults)
  }, [testCases, selectedFunction])

  const addTestCase = () => {
    setTestCases([
      ...testCases,
      {
        name: `Test ${testCases.length + 1}`,
        input: '',
        expected: '',
        enabled: true,
      },
    ])
  }

  const updateTestCase = (index: number, field: keyof TestCase, value: any) => {
    const updated = [...testCases]
    updated[index] = { ...updated[index], [field]: value }
    setTestCases(updated)
  }

  const removeTestCase = (index: number) => {
    setTestCases(testCases.filter((_, i) => i !== index))
  }

  return (
    <PanelGroup direction='vertical'>
      <Panel defaultSize={40} minSize={20}>
        <div className='tester-config'>
          <div className='config-header'>
            <label>
              Function:
              <select
                value={selectedFunction}
                onChange={(e) =>
                  setSelectedFunction(e.target.value as TesterFunction)
                }
              >
                <option value='satori'>satori()</option>
                <option value='stringLength'>String Utils</option>
              </select>
            </label>
            <button onClick={runTests}>Run All Tests</button>
            <button onClick={addTestCase}>Add Test Case</button>
          </div>

          <div className='test-cases'>
            {testCases.map((tc, index) => (
              <div
                key={index}
                className={`test-case ${tc.enabled ? '' : 'disabled'}`}
              >
                <input
                  type='checkbox'
                  checked={tc.enabled}
                  onChange={(e) =>
                    updateTestCase(index, 'enabled', e.target.checked)
                  }
                />
                <input
                  type='text'
                  placeholder='Test name'
                  value={tc.name}
                  onChange={(e) =>
                    updateTestCase(index, 'name', e.target.value)
                  }
                  className='test-name'
                />
                <textarea
                  placeholder={
                    selectedFunction === 'satori'
                      ? 'JSX code...'
                      : 'Input text...'
                  }
                  value={tc.input}
                  onChange={(e) =>
                    updateTestCase(index, 'input', e.target.value)
                  }
                  className='test-input'
                />
                <button
                  onClick={() => removeTestCase(index)}
                  className='remove-btn'
                >
                  Remove
                </button>
              </div>
            ))}
          </div>
        </div>
      </Panel>
      <PanelResizeHandle />
      <Panel defaultSize={60} minSize={30}>
        <div className='test-results'>
          <div className='results-header'>
            <span>Results</span>
            <span className='count'>
              {Object.keys(results).length} test(s) run
            </span>
          </div>
          <div className='results-content'>
            {Object.keys(results).length === 0 ? (
              <div className='no-results'>
                Click &quot;Run All Tests&quot; to execute
              </div>
            ) : (
              <div className='results-list'>
                {testCases
                  .filter((tc) => tc.enabled && results[tc.name])
                  .map((tc) => {
                    const result = results[tc.name]
                    return (
                      <div
                        key={tc.name}
                        className={`result-item ${
                          result.error ? 'error' : 'success'
                        }`}
                      >
                        <div className='result-header'>
                          <strong>{tc.name}</strong>
                          <span className='time'>
                            {result.time.toFixed(2)}ms
                          </span>
                        </div>
                        {result.error ? (
                          <div className='result-error'>{result.error}</div>
                        ) : (
                          <pre className='result-output'>
                            {typeof result.output === 'string'
                              ? result.output.substring(0, 500) +
                                (result.output.length > 500 ? '...' : '')
                              : JSON.stringify(result.output, null, 2)}
                          </pre>
                        )}
                      </div>
                    )
                  })}
              </div>
            )}
          </div>
        </div>
      </Panel>
    </PanelGroup>
  )
}

export default function Tester() {
  const [mode, setMode] = useState<Mode>('playground')

  return (
    <div className='tester-container'>
      <Toaster
        toastOptions={{
          style: { fontSize: 13, borderRadius: 6 },
        }}
      />
      <nav className='tester-nav'>
        <h1>Satori Function Tester</h1>
        <div className='mode-toggle'>
          <button
            className={mode === 'playground' ? 'active' : ''}
            onClick={() => setMode('playground')}
          >
            Playground
          </button>
          <button
            className={mode === 'tester' ? 'active' : ''}
            onClick={() => setMode('tester')}
          >
            Function Tester
          </button>
        </div>
      </nav>
      <main className='tester-main'>
        {mode === 'playground' ? <PlaygroundMode /> : <TesterMode />}
      </main>
      <style>{`
        .tester-container {
          display: flex;
          flex-direction: column;
          height: 100vh;
          background: #fff;
        }
        .tester-nav {
          display: flex;
          align-items: center;
          justify-content: space-between;
          padding: 12px 24px;
          border-bottom: 1px solid #e0e0e0;
          background: #fafafa;
        }
        .tester-nav h1 {
          font-size: 18px;
          font-weight: 600;
          margin: 0;
        }
        .mode-toggle {
          display: flex;
          gap: 4px;
        }
        .mode-toggle button {
          padding: 8px 16px;
          border: 1px solid #ccc;
          background: #fff;
          cursor: pointer;
          font-size: 14px;
        }
        .mode-toggle button:first-child {
          border-radius: 4px 0 0 4px;
        }
        .mode-toggle button:last-child {
          border-radius: 0 4px 4px 0;
        }
        .mode-toggle button.active {
          background: #0070f3;
          color: #fff;
          border-color: #0070f3;
        }
        .tester-main {
          flex: 1;
          overflow: hidden;
        }
        .editor-panel, .preview-panel, .tester-config, .test-results {
          display: flex;
          flex-direction: column;
          height: 100%;
        }
        .editor-header, .preview-header, .config-header, .results-header {
          display: flex;
          align-items: center;
          justify-content: space-between;
          padding: 12px 16px;
          background: #f5f5f5;
          border-bottom: 1px solid #e0e0e0;
          font-weight: 500;
        }
        .editor-header button, .preview-header button {
          padding: 6px 12px;
          background: #0070f3;
          color: #fff;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 13px;
        }
        .editor-header button:disabled {
          background: #ccc;
          cursor: not-allowed;
        }
        .preview-controls {
          display: flex;
          gap: 16px;
          padding: 8px 16px;
          background: #fafafa;
          border-bottom: 1px solid #e0e0e0;
        }
        .preview-controls label {
          display: flex;
          align-items: center;
          gap: 8px;
          font-size: 13px;
        }
        .preview-controls input {
          padding: 4px 8px;
          border: 1px solid #ccc;
          border-radius: 4px;
          width: 80px;
        }
        .monaco-container {
          flex: 1;
          overflow: hidden;
        }
        .preview-content {
          flex: 1;
          overflow: auto;
          padding: 16px;
          display: flex;
          align-items: center;
          justify-content: center;
          background: #fff;
        }
        .svg-preview {
          max-width: 100%;
          max-height: 100%;
        }
        .svg-preview svg {
          max-width: 100%;
          max-height: 100%;
        }
        .error-box {
          color: #d32f2f;
          background: #ffebee;
          padding: 16px;
          border-radius: 4px;
          width: 100%;
        }
        .error-box pre {
          margin: 8px 0 0;
          font-size: 12px;
          overflow: auto;
        }
        .loading {
          color: #666;
        }
        .config-header {
          gap: 12px;
        }
        .config-header label {
          display: flex;
          align-items: center;
          gap: 8px;
          font-size: 14px;
        }
        .config-header select {
          padding: 6px 10px;
          border: 1px solid #ccc;
          border-radius: 4px;
          font-size: 14px;
        }
        .config-header button {
          padding: 6px 12px;
          background: #0070f3;
          color: #fff;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 13px;
        }
        .test-cases {
          flex: 1;
          overflow: auto;
          padding: 16px;
        }
        .test-case {
          display: flex;
          gap: 8px;
          align-items: flex-start;
          padding: 12px;
          margin-bottom: 8px;
          background: #f9f9f9;
          border-radius: 4px;
        }
        .test-case.disabled {
          opacity: 0.5;
        }
        .test-name {
          width: 100px;
        }
        .test-input {
          flex: 1;
          height: 60px;
          font-family: monospace;
          font-size: 12px;
          padding: 8px;
          border: 1px solid #ccc;
          border-radius: 4px;
          resize: vertical;
        }
        .remove-btn {
          padding: 4px 8px;
          background: #dc3545;
          color: #fff;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          font-size: 12px;
        }
        .results-header .count {
          font-size: 13px;
          color: #666;
        }
        .results-content {
          flex: 1;
          overflow: auto;
          padding: 16px;
        }
        .no-results {
          color: #666;
          text-align: center;
          padding: 32px;
        }
        .results-list {
          display: flex;
          flex-direction: column;
          gap: 12px;
        }
        .result-item {
          border: 1px solid #e0e0e0;
          border-radius: 4px;
          overflow: hidden;
        }
        .result-item.error {
          border-color: #dc3545;
        }
        .result-header {
          display: flex;
          justify-content: space-between;
          padding: 8px 12px;
          background: #f5f5f5;
          font-size: 13px;
        }
        .result-item.error .result-header {
          background: #ffebee;
        }
        .time {
          color: #666;
          font-size: 12px;
        }
        .result-error {
          padding: 12px;
          color: #dc3545;
          font-size: 13px;
        }
        .result-output {
          margin: 0;
          padding: 12px;
          font-size: 12px;
          background: #fafafa;
          overflow: auto;
          max-height: 200px;
          white-space: pre-wrap;
          word-break: break-all;
        }
      `}</style>
    </div>
  )
}
