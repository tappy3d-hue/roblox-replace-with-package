local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")

-- 1. パッケージ元となるモデルを取得
local packageSource = game.ReplicatedStorage:FindFirstChild("TargetPackage")

if not packageSource then
	warn("エラー: ReplicatedStorageに 'TargetPackage' が見つかりません。")
	return
end

local selectedObjects = Selection:Get()

if #selectedObjects == 0 then
	warn("エラー: 置き換え対象の古いモデルを選択してください。")
	return
end

-- 2. Ctrl+Z（元に戻す）に対応させるための記録開始
ChangeHistoryService:SetWaypoint("ReplaceModelsWithPackage_Start")

local count = 0

for _, oldModel in pairs(selectedObjects) do
	-- 選択されたものがModelクラスかどうかを確認
	if oldModel:IsA("Model") then
		local newPackage = packageSource:Clone()

		-- 3. 古いモデルの座標と回転（Pivot）を引き継ぐ
		newPackage:PivotTo(oldModel:GetPivot())
		newPackage.Parent = oldModel.Parent
		newPackage.Name = oldModel.Name -- 名前も元のモデルから引き継ぐ

		-- 4. 古いモデルを削除
		oldModel:Destroy()

		count += 1
	end
end

-- 記録終了
ChangeHistoryService:SetWaypoint("ReplaceModelsWithPackage_End")

print(count .. " 個のモデルをパッケージに置き換えました！")
