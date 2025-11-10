import Foundation
import SceneKit
import SwiftUI

class BabyModel3DService: ObservableObject {
    @Published var currentModel: SCNScene?
    @Published var isLoading = false
    @Published var errorMessage: String?

    static let shared = BabyModel3DService()

    private init() {}

    // MARK: - Load 3D Model

    func loadModel(for week: Int) async {
        await MainActor.run {
            isLoading = true
        }

        // In a real app, you would load actual 3D models from your bundle or download them
        // For now, we'll create procedural models based on week
        let scene = createProceduralBabyModel(for: week)

        await MainActor.run {
            currentModel = scene
            isLoading = false
        }
    }

    // MARK: - Create Procedural Model

    private func createProceduralBabyModel(for week: Int) -> SCNScene {
        let scene = SCNScene()

        // Calculate size based on week
        let scale = getBabySize(for: week)

        // Create body (ellipsoid)
        let bodyGeometry = SCNSphere(radius: scale.body)
        bodyGeometry.segmentCount = 32
        let bodyNode = SCNNode(geometry: bodyGeometry)
        bodyNode.position = SCNVector3(0, 0, 0)

        // Apply material
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.85, blue: 0.8, alpha: 1.0)
        bodyMaterial.specular.contents = UIColor.white
        bodyMaterial.shininess = 0.2
        bodyGeometry.materials = [bodyMaterial]

        scene.rootNode.addChildNode(bodyNode)

        // Create head (sphere) - proportionally larger early on
        let headSize = scale.body * getHeadRatio(for: week)
        let headGeometry = SCNSphere(radius: headSize)
        headGeometry.segmentCount = 32
        let headNode = SCNNode(geometry: headGeometry)
        headNode.position = SCNVector3(0, scale.body + headSize * 0.7, 0)

        let headMaterial = SCNMaterial()
        headMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.87, blue: 0.82, alpha: 1.0)
        headMaterial.specular.contents = UIColor.white
        headMaterial.shininess = 0.2
        headGeometry.materials = [headMaterial]

        scene.rootNode.addChildNode(headNode)

        // Add limbs for later weeks
        if week >= 8 {
            addLimbs(to: scene, scale: scale)
        }

        // Add lighting
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light!.type = .omni
        lightNode.light!.color = UIColor.white
        lightNode.position = SCNVector3(x: 10, y: 10, z: 10)
        scene.rootNode.addChildNode(lightNode)

        let ambientLightNode = SCNNode()
        ambientLightNode.light = SCNLight()
        ambientLightNode.light!.type = .ambient
        ambientLightNode.light!.color = UIColor(white: 0.6, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLightNode)

        // Add camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 0, y: 0, z: 15)
        scene.rootNode.addChildNode(cameraNode)

        return scene
    }

    // MARK: - Helper Methods

    private func getBabySize(for week: Int) -> (body: CGFloat, limbs: CGFloat) {
        // Approximate sizes based on pregnancy week (in cm, scaled down)
        switch week {
        case 1...4:
            return (0.1, 0.02)
        case 5...8:
            return (0.5, 0.1)
        case 9...12:
            return (1.5, 0.3)
        case 13...16:
            return (3.0, 0.6)
        case 17...20:
            return (4.5, 1.0)
        case 21...24:
            return (5.5, 1.3)
        case 25...28:
            return (6.5, 1.6)
        case 29...32:
            return (7.5, 1.9)
        case 33...36:
            return (8.5, 2.2)
        case 37...40:
            return (9.5, 2.5)
        default:
            return (1.0, 0.2)
        }
    }

    private func getHeadRatio(for week: Int) -> CGFloat {
        // Head is proportionally larger in early weeks
        if week <= 12 {
            return 0.8
        } else if week <= 20 {
            return 0.7
        } else if week <= 30 {
            return 0.6
        } else {
            return 0.5
        }
    }

    private func addLimbs(to scene: SCNScene, scale: (body: CGFloat, limbs: CGFloat)) {
        let limbRadius = scale.limbs * 0.15
        let limbLength = scale.limbs

        // Arms
        let leftArm = createLimb(radius: limbRadius, length: limbLength)
        leftArm.position = SCNVector3(-scale.body * 0.7, scale.body * 0.3, 0)
        leftArm.eulerAngles = SCNVector3(0, 0, CGFloat.pi / 6)
        scene.rootNode.addChildNode(leftArm)

        let rightArm = createLimb(radius: limbRadius, length: limbLength)
        rightArm.position = SCNVector3(scale.body * 0.7, scale.body * 0.3, 0)
        rightArm.eulerAngles = SCNVector3(0, 0, -CGFloat.pi / 6)
        scene.rootNode.addChildNode(rightArm)

        // Legs
        let leftLeg = createLimb(radius: limbRadius, length: limbLength * 1.2)
        leftLeg.position = SCNVector3(-scale.body * 0.4, -scale.body * 0.8, 0)
        leftLeg.eulerAngles = SCNVector3(0, 0, CGFloat.pi / 12)
        scene.rootNode.addChildNode(leftLeg)

        let rightLeg = createLimb(radius: limbRadius, length: limbLength * 1.2)
        rightLeg.position = SCNVector3(scale.body * 0.4, -scale.body * 0.8, 0)
        rightLeg.eulerAngles = SCNVector3(0, 0, -CGFloat.pi / 12)
        scene.rootNode.addChildNode(rightLeg)
    }

    private func createLimb(radius: CGFloat, length: CGFloat) -> SCNNode {
        let limbGeometry = SCNCylinder(radius: radius, height: length)
        let limbNode = SCNNode(geometry: limbGeometry)

        let limbMaterial = SCNMaterial()
        limbMaterial.diffuse.contents = UIColor(red: 1.0, green: 0.85, blue: 0.8, alpha: 1.0)
        limbMaterial.specular.contents = UIColor.white
        limbMaterial.shininess = 0.2
        limbGeometry.materials = [limbMaterial]

        return limbNode
    }

    // MARK: - Model Information

    func getModelInfo(for week: Int) -> BabyModelInfo {
        BabyModelInfo(
            week: week,
            size: getBabySizeDescription(for: week),
            weight: getBabyWeightDescription(for: week),
            development: getDevelopmentMilestone(for: week)
        )
    }

    private func getBabySizeDescription(for week: Int) -> String {
        switch week {
        case 1...4: return "Poppy seed (1-2mm)"
        case 5...8: return "Blueberry (1-2cm)"
        case 9...12: return "Lime (5-6cm)"
        case 13...16: return "Avocado (11-12cm)"
        case 17...20: return "Banana (16-18cm)"
        case 21...24: return "Ear of corn (26-28cm)"
        case 25...28: return "Cauliflower (34-36cm)"
        case 29...32: return "Butternut squash (40-42cm)"
        case 33...36: return "Pineapple (45-47cm)"
        case 37...40: return "Watermelon (48-51cm)"
        default: return "Growing"
        }
    }

    private func getBabyWeightDescription(for week: Int) -> String {
        switch week {
        case 1...4: return "Less than 1g"
        case 5...8: return "1-2g"
        case 9...12: return "14-28g"
        case 13...16: return "100-140g"
        case 17...20: return "240-300g"
        case 21...24: return "540-680g"
        case 25...28: return "900-1100g"
        case 29...32: return "1500-1800g"
        case 33...36: return "2200-2600g"
        case 37...40: return "2900-3600g"
        default: return "Growing"
        }
    }

    private func getDevelopmentMilestone(for week: Int) -> String {
        switch week {
        case 1...4: return "Cell division and implantation"
        case 5...8: return "Heart begins to beat, neural tube forms"
        case 9...12: return "All major organs formed, fingers and toes develop"
        case 13...16: return "Can make facial expressions, hearing develops"
        case 17...20: return "Can hear sounds, rapid brain development"
        case 21...24: return "Lungs developing, can sense light"
        case 25...28: return "Eyes can open, brain development continues"
        case 29...32: return "Rapid weight gain, bones fully developed"
        case 33...36: return "Final organ development, gaining fat"
        case 37...40: return "Full term, ready for birth"
        default: return "Developing normally"
        }
    }
}

// MARK: - Baby Model Info

struct BabyModelInfo {
    let week: Int
    let size: String
    let weight: String
    let development: String
}

// MARK: - SwiftUI SceneView Wrapper

struct Baby3DView: UIViewRepresentable {
    let scene: SCNScene

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.scene = scene
        sceneView.allowsCameraControl = true
        sceneView.autoenablesDefaultLighting = false
        sceneView.backgroundColor = .clear

        // Add rotation animation
        let rotateAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 10)
        let repeatAction = SCNAction.repeatForever(rotateAction)
        scene.rootNode.runAction(repeatAction)

        return sceneView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.scene = scene
    }
}
