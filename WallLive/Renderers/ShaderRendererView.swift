import AppKit
import MetalKit

final class ShaderRendererView: NSView, MTKViewDelegate, Pausable, FPSAdjustable, Teardownable {
    private var metalView: MTKView!
    private var device: MTLDevice!
    private var commandQueue: MTLCommandQueue!
    private var pipelineState: MTLRenderPipelineState?
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    struct Uniforms {
        var time: Float
        var resolution: SIMD2<Float>
    }

    init(shaderKey: String, fps: Int) {
        super.init(frame: .zero)

        guard let device = MTLCreateSystemDefaultDevice() else { return }
        self.device = device
        self.commandQueue = device.makeCommandQueue()

        metalView = MTKView(frame: .zero, device: device)
        metalView.delegate = self
        metalView.preferredFramesPerSecond = fps
        metalView.colorPixelFormat = .bgra8Unorm
        metalView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        metalView.autoresizingMask = [.width, .height]
        addSubview(metalView)

        buildPipeline(shaderKey: shaderKey)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        metalView.frame = bounds
    }

    private func buildPipeline(shaderKey: String) {
        guard let fragmentSource = ShaderLibrary.source(for: shaderKey) else { return }

        let vertexSource = ShaderLibrary.vertexSource
        let fullSource = vertexSource + "\n" + fragmentSource

        do {
            let library = try device.makeLibrary(source: fullSource, options: nil)
            let vertexFn = library.makeFunction(name: "vertex_main")
            let fragmentFn = library.makeFunction(name: "fragment_main")

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertexFn
            descriptor.fragmentFunction = fragmentFn
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

            pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            print("WallLive: shader compile error: \(error)")
        }
    }

    func draw(in view: MTKView) {
        guard let pipeline = pipelineState,
              let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            return
        }

        var uniforms = Uniforms(
            time: Float(CACurrentMediaTime() - startTime),
            resolution: SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height))
        )

        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<Uniforms>.size, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func pause() { metalView?.isPaused = true }
    func resume() { metalView?.isPaused = false }
    func setFPS(_ fps: Int) { metalView?.preferredFramesPerSecond = fps }
    func teardown() { metalView?.isPaused = true }
}
